# Sprint 20261209T055814Z

Decisions: the user's request of 2026-12-09 (the user's words: "Create the last backlog sweep delivery to finish all the rest items needed too please! And finally we will empty the 1300 entries", then "Plan first! For this case please") plans one sweep sprint, sweep eight (docs/sprints/sprint.20261209T055814Z.md; change backlog-sweep-eight, branch chore/backlog-sweep-eight), written in this one run (change plan-final-backlog-sweep), no split, every file fitting one task: it takes every backlog file left under docs/backlog/ on main at f2b7a94, the 33 files the earlier sweep plans held until Glass warm round 2 merged, 246 entries (the request estimated about 270; the files hold 246 headings at f2b7a94), so that once the queued sweeps (the first sweep, docs/sprints/sprint.20261204T002453Z.md, delivering on its own branch; sweeps two to four, docs/sprints/sprint.20261204T215000Z.md to 215002Z; sweeps five to seven, docs/sprints/sprint.20261204T221834Z.md to 221836Z) and this one merge, docs/backlog/ holds no entry; the hold is lifted: Glass warm round 2's look sprints (#379, #381, #382, #385), facet-polish (#362), and containers (#388) have merged, each of the 33 source files was checked on main at f2b7a94 and exists, and docs/queue-backlog.md records the lift; the first sweep's ten backlog files are no longer on main (its plan moved them into its sprint file), so this plan touches none of them; this sprint holds 18 tasks, one per backlog file for the larger files and one per folder where a folder's files are small: (1) carat/plugins/finder, three files, 20 entries; (2) carat/plugins/explorer, three files, 21; (3) carat/domain status_slots.rb, start_art.rb, float_window.rb, and diagnostic.rb, 16; (4) carat/adapters/editor_assembly.rb, 10; (5) carat/adapters/frame_presenter.rb, 41; (6) carat/adapters/tab_bar.rb, 10; (7) carat/adapters/status_bar.rb, 10; (8) the small rendering adapters indent_guides.rb, painted_rows.rb, screen_presenter.rb, sgr_table.rb, and whitespace_marks.rb, 8; (9) carat/adapters/input_controller.rb, 7; (10) carat/domain/command_grammar.rb, 13; (11) carat/domain highlight.rb and themes.rb, 11; (12) carat/plugin_api.rb, 9; (13) carat/plugins/git_signs/plugin.rb, 16; (14) carat/use_cases/discovery, two files, 14; (15) carat/use_cases/plugins, three files, 20; (16) config/default.caratrc, 3; (17) carat/doubles/fake_terminal.rb, 1; (18) docs/compatibility.md, 16, last, since a compatibility row a code fix changes is that fix's task's to write; security first: tasks 1 to 4 hold the security entries (the finder's preview path, security Low (5), and its preview rows, sweep note 34; grep's format code points, security Low (3); the explorer's tree names, sweep note 45; a server's progress title, security Low (3); the state directory's link check, sweep note 20), and each task fixes its security entries before the others; each entry is moved here whole and its backlog file removed, on the recipe of the earlier sweeps: each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix; the triage happens at delivery, against main then, so each Where line gives the files' lines at planning (f2b7a94) and the lines the entries cite; with Glass warm round 2 merged, docs/design.md states the look, so a live entry is fixed to it, and only one whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) is recorded whole in docs/sprints/deferred.md instead; each entry is in exactly one sprint, these in no other sprint file: the features sprint (docs/sprints/sprint.20261203T220601Z.md) task 3, finder-path-safe, keeps its twin entry "The file finder shows paths as the file lists them" and the one format code point table, while this sprint, delivered first, fixes its own finder and grep entries (task 1), which that task then finds fixed; the async sprint (#350) and the git sprint (#365) cited grep.rb's two synchronous-read entries, plugin_api.rb's highlight entry, and git_signs' BRANCH and COUNTS entry without moving them, so they are held here and close as gone where those deliveries answered them; sweep two's tasks 1 and 9 set aside their git_signs and plugin_api.rb parts while Glass warm round 2 had not merged: round 2 has merged, so sweep two makes those parts with its own entries; sweep seven task 7 holds tab-bar-tidy's stale first-tab scenarios; the queue items naming entries of these files move with them, each line whole in one task's Entry and cited in the others: from docs/queue-feature.md, Pool items 1 `sidebar-head-tidy` (task 5), 2 `tab-bar-tidy` (task 6), 3 `terminal-colors` (task 8), 5 `finder-word` and `panel-surface` (task 1), and 12 `bidi-controls` (task 1) leave, their other parts being in sweeps six and seven, and the Pool is renumbered; from docs/queue-backlog.md, Pool items 1 `assembly-tidy` (task 4), 3 `render-tidy-c` (task 3), 4 `comment-wrap-tidy` and `messages-tidy-b` (task 6), 6's `plugin-host-tidy-b`, `render-tidy-b`, and `recent-files-tidy` (task 2), 8 the Sweep-32 groups (task 10), and 9's `sweep-bugs` and `plugin-api-requests` (task 12) leave, their other parts being in the earlier sweeps, and the Pool is renumbered; the other Pool lines stay, naming no backlog entry outside a sprint file once docs/backlog/ is empty; docs/backlog/ keeps a .gitkeep, so the folder the docs name stays for findings recorded later; tools/workflow_test.sh's v1-records row and tools/readme_rewrite_test.sh's backlog-moved group, which read frame_presenter.rb's and compatibility.md's backlog files, read this sprint file now; docs/sprints/deferred.md's entries are no backlog files and stay deferred (its L11, the sidebar head's branch, touches tasks 3 and 5: a fix that closes it says so in its design); the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md) covers the kept backlog files, none once this merges, and this sprint closes its own v1 entries as gone; ordering: on track A right after sweep seven (docs/sprints/sprint.20261204T221836Z.md), before mermaid-diagrams (docs/sprints/sprint.20261204T152750Z.md), motion (docs/sprints/sprint.20261205T113104Z.md), and features (docs/sprints/sprint.20261203T220601Z.md), recorded in docs/queue-feature.md; delivered under the overlap rule the user set on 2026-12-04: no code shared with a running delivery beyond docs/, openspec/, the Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh, and README.md.

## Task 1: The finder plugin's backlog is triaged and its live entries fixed, its security entries first

- Source: 3 backlog files, 20 entries: docs/backlog/carat/plugins/finder/plugin.rb.md (12); docs/backlog/carat/plugins/finder/grep.rb.md (5); docs/backlog/carat/plugins/finder/matcher.rb.md (3); docs/queue-feature.md Pool item 5, `finder-word` (both its headings here) with `panel-surface` (task 5), and Pool item 12, `bidi-controls` (sweep note 34 here, note 45 in task 2, its soft hyphen in docs/sprints/sprint.20261204T221835Z.md): both lines leave the queue, whole in this task's Entry
- Heading: ## A resize with the finder open is untested; ## The finder re-reads its preview on every key; ## The finder's open with no file window replaces the explorer's tree; ### Quality advisory: finder FRAME literal ignores winborder (carat/plugins/finder/plugin.rb:32); ### The finder copies the explorer and the explorer loses a followed file; ### The finder lists hidden .ruby-lsp files the explorer hides; ### The finder's tab pick repeats the open_file call of its default branch; ### The file finder builds its empty lists with Grep.no_strings (sprint-20 sweep quality, plugin.rb:70); ### The action descriptions of plugin.finder.next, previous, open_split, (sprint-20 sweep quality, plugin.rb:89); ## Findings of finder-grep-preview after its package step; ### Space f w takes no word to the right of a blank cursor; ### the file finder's preview rows from read_file go to at carat/plugins/finder/plugin.rb:516 (sprint-30 sweep quality, note 34); ### Grep picker reads every file synchronously when it opens; ### Grep helper duplication with the plugin; ### Column_at puts the cursor on the line's first byte equal to the query's (sprint-20 sweep quality, grep.rb:137); ### Grep rows still pass the other invisible format code points; ### The grep picker's file reads stay synchronous on the editor thread; ## The finder's sort key relies on the host's file cap; ## Small tidy-ups in the finder and the plugin host; ### word_at counts every non-ASCII character as a word character
- Where: carat/plugins/finder/plugin.rb:1 to :959 (959 lines at f2b7a94), its entries citing :32, :70, :89, :102, :276, :319, :321, :332, :333, :516 as of their writing; carat/plugins/finder/grep.rb:1 to :757 (757 lines at f2b7a94), its entries citing :137, :221 as of their writing; carat/plugins/finder/matcher.rb:1 to :379 (379 lines at f2b7a94), its entries citing :1, :25 as of their writing; the async sprint (docs/sprints/sprint.20261202T105008Z.md, merged as #350), task 7, streamed the grep picker's reads and cited grep.rb's two synchronous-read entries without moving them, so they likely close as gone; the features sprint (docs/sprints/sprint.20261203T220601Z.md), task 3, finder-path-safe, holds the twin entry "The file finder shows paths as the file lists them" and the one table of format code points, which stay there, while this task, delivered first, fixes its own preview path, preview row, and grep format code point entries; the first sweep's bench entry (docs/sprints/sprint.20261204T002453Z.md) only cites "Grep helper duplication with the plugin", held here; docs/sprints/deferred.md's stacked preview (candidate D) stays deferred; preview-thirds (#387) rewrote the preview's layout, so many cited lines moved
- Accepted when: each of the 20 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an editor_finder, editor_finder_grep, editor_finder_grep_preview, or plugins_finder_matcher row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (20):
  From docs/backlog/carat/plugins/finder/plugin.rb.md (12):

  ## A resize with the finder open is untested

  - Where: `carat/plugins/finder/plugin.rb` line 102, which re-lays the floats on a resize and turns the preview on or off at 100 columns. Quality review of `file-finder`.
  - Why it matters: the preview's width threshold on a resize has no row.
  - Fix outline: add a `test/editor_finder.rb` row that resizes the harness from 80 to 120 columns with the finder open and expects the preview float.
  - Also: test/editor_finder.rb
  - Category: plugins
  - Added: 2026-11-10

  ## The finder re-reads its preview on every key

  - Where: `carat/plugins/finder/plugin.rb` line 276, `refresh`, which reads the highlighted file (up to 256 KiB) through `read_file` on every keystroke and highlight move. Quality review of `file-finder`.
  - Why it matters: typing a query re-reads the same file when the highlighted path does not change.
  - Fix outline: keep the last previewed path, height, and lines, and read again only when the path or the height changed.
  - Category: plugins
  - Added: 2026-11-10

  ## The finder's open with no file window replaces the explorer's tree

  - Where: `carat/plugins/finder/plugin.rb:319` against `carat/plugins/explorer/plugin.rb:284`. Periodic quality at ce6abdb; queue item `finder-grep`.
  - Why it matters: `open_path` passes `editing_window` 0, which resolves to the current window, so with only the tree shown the file replaces the tree's scratch buffer; the open-by-how dispatch is copied in both plugins and untested.
  - Fix outline: handle target 0 as the explorer does, with a `test/editor_finder.rb` row; consider one shared plugin API helper.
  - Also: carat/plugins/explorer/plugin.rb, test/editor_finder.rb
  - Category: plugins
  - Added: 2026-11-10

  ### Quality advisory: finder FRAME literal ignores winborder (carat/plugins/finder/plugin.rb:32)

  - Location: carat/plugins/finder/plugin.rb:32
  - Why: FRAME = 4 restates FloatWindow.frame_width(1) as a literal, so under winborder none the finder keeps a 3-column right margin and a 2-column gap.
  - Fix: expose the frame width through PluginApi in float-placement and derive the finder's sizes from it.
  - Category: plugins
  - Added: 2026-11-14

  ### The finder copies the explorer and the explorer loses a followed file

  - Location: carat/plugins/finder/plugin.rb:321, 336, 177 and carat/plugins/explorer/plugin.rb:420 (sprint-4 sweep, quality).
  - Why: open_path, report, and ignored repeat the explorer's; finish_rename moves @followed only on an exact match, so a file inside a renamed directory keeps its old path.
  - Fix: add the shared helpers to PluginApi; rewrite @followed on a path-plus-slash prefix with a test.
  - Also: carat/plugins/explorer/plugin.rb
  - Category: plugins
  - Added: 2026-11-14

  ### The finder lists hidden .ruby-lsp files the explorer hides
  - Location: carat/plugins/finder/plugin.rb
  - Why: a ruby-lsp project shows .ruby-lsp/Gemfile and .gitignore first in Ctrl-P while plugin.explorer.show_hidden false hides them
  - Fix: apply the explorer's hidden and ignore rules to the finder's file list
  - Also: .gitignore
  - Category: plugins
  - Added: 2026-11-16

  ### The finder's tab pick repeats the open_file call of its default branch
  - Location: carat/plugins/finder/plugin.rb:332 (open_path, the when :tab branch)
  - Why: the :tab branch's target == 0 arm repeats the else branch's host.open_file(target, path) inside a ternary, so the default open lives in two places and can drift (two quality advisories, duplication and simplicity, merged here)
  - Fix: before the case, map how to the default when it is :tab and target is 0 (or guard so :tab reaches open_as_tab only when target != 0), leaving when :tab to call open_as_tab alone and the zero case to fall through to the one open_file call
  - Category: plugins
  - Added: 2026-11-18

  ### The file finder builds its empty lists with Grep.no_strings (sprint-20 sweep quality, plugin.rb:70)

  - Location: `carat/plugins/finder/plugin.rb:70`
  - Why: the file finder builds its empty lists with Grep.no_strings (lines 70, 196, 296, 350), so the path picker depends on the grep index for a typed-empty-array helper
  - Fix: move no_strings and no_ints to a neutral place in the finder (Matcher or a small helper module) or build them locally
  - Merged: ### Coupling (sprint-20 sweep quality, plugin.rb:70)
  - Location: `carat/plugins/finder/plugin.rb:70`
  - Why: coupling: the plugin builds its own typed empty lists through Grep.no_strings (70, 195, 296, 350), and Grep exposes the general helpers no_strings, no_ints, and utf8_size as public class methods of the content index
  - Fix: give the plugin its own private typed-empty helper (or one small Finder module both require) and make Grep's helpers private
  - Category: plugins
  - Added: 2026-11-19

  ### The action descriptions of plugin.finder.next, previous, open_split, (sprint-20 sweep quality, plugin.rb:89)

  - Location: `carat/plugins/finder/plugin.rb:89`
  - Why: the action descriptions of plugin.finder.next, previous, open_split, open_vsplit, and open_tab still say 'file' though they now also move over and open the grep picker's line rows
  - Fix: say 'row' (the highlighted row) in the manifest and the matching docs/actions.md rows
  - Merged: ### Stale descriptions (sprint-20 sweep quality, plugin.rb:89)
  - Location: `carat/plugins/finder/plugin.rb:89`
  - Why: stale descriptions: plugin.finder.next, previous, open_split, open_vsplit, and open_tab say file, but the same actions move and open grep lines on <leader>fg
  - Fix: describe them as the highlighted row or match (and the rows in docs/actions.md)
  - Also: docs/actions.md
  - Category: plugins
  - Added: 2026-11-19

  ## Findings of finder-grep-preview after its package step

  - security Low (5) carat/plugins/finder/plugin.rb:333 The file finder's preview title and rows still show the listed path without sanitizing it. A file name checked into an untrusted repository can contain U+202E or a zero-width character and make the finder display a different path from the one it opens. C0 control bytes are already shown as X by the frame presenter, so no escape sequence reaches t
  - quality advisory the removed findings file of finder-grep-preview duplication: the entries at lines 35, 40, and 45 repeat the entries at lines 1, 6, and 11 verbatim (the retro notes appended twice); fix: drop lines 35 to 48
  - quality advisory the removed findings file of finder-grep-preview duplication: the entry 'File finder rows and preview title show the listed path unsanitized' restates the entry at line 26 ('The file finder shows paths as the file lists them') with the same fix; fix: merge the two into one entry, keeping the security rating and the U+202E test outline
  - Category: security
  - Added: 2026-11-20

  ### Space f w takes no word to the right of a blank cursor
  - Location: carat/plugins/finder/plugin.rb `word_under_cursor`, carat/plugins/finder/matcher.rb `word_at`.
  - Why: Neovim's cword takes the next word to the right on the line when the cursor is on a blank; the queue entry asks for the empty grep on a blank, so this change opens it empty, which differs from Neovim for a user who expects the nearest word.
  - Fix: when word_at finds no word at the column, scan right on the same line for the first keyword byte and return its run; add a table row and a spec scenario, and change the compatibility row.
  - Also: carat/plugins/finder/matcher.rb
  - Category: plugins
  - Added: 2026-11-22

  ### the file finder's preview rows from read_file go to at carat/plugins/finder/plugin.rb:516 (sprint-30 sweep quality, note 34)

  - Location: carat/plugins/finder/plugin.rb:516
  - Why: the file finder's preview rows from read_file go to the float unsanitized while the grep preview's rows and every title go through SafeText.of, and safe_text.rb:6 and the map (area 15) call SafeText the one sanitizer of the finder's rows, titles, and previews, so bidirectional and zero-width characters of a file's first rows reach the float only in this picker
  - Fix: map the read lines through SafeText.of in preview_lines, with a case in test/editor_finder.rb, or narrow the comment and the map to what is sanitized
  - Also: test/editor_finder.rb
  - Category: plugins
  - Added: 2026-11-23

  From docs/backlog/carat/plugins/finder/grep.rb.md (5):

  ### Grep picker reads every file synchronously when it opens
  - Location: carat/plugins/finder/grep.rb, Grep#load
  - Why: a large tree makes the editor wait once at open (one read_file call per file, up to 100,000 stored lines); the user's nothing-waits rule is only met by bounding it.
  - Fix: stream the read as a background task once finder-streaming and plugin-tasks land after spinel-bump, searching what has arrived.
  - Category: plugins
  - Added: 2026-11-19

  ### Grep helper duplication with the plugin
  - Location: carat/plugins/finder/grep.rb (strings, ints), carat/plugins/finder/plugin.rb (no_paths)
  - Why: the typed-empty array helpers repeat across two classes of one plugin.
  - Fix: one shared helper per type in the plugin directory, used by both.
  - Also: carat/plugins/finder/plugin.rb
  - Category: plugins
  - Added: 2026-11-19

  ### Column_at puts the cursor on the line's first byte equal to the query's (sprint-20 sweep quality, grep.rb:137)

  - Location: `carat/plugins/finder/grep.rb:137`
  - Why: column_at puts the cursor on the line's first byte equal to the query's first byte, not on the start of the match Matcher scored (span_score tightens to a later span), so 'abc' over 'a = x; abc' opens at column 0, away from the hit; the file-finder spec encodes the same weak rule
  - Fix: answer the tightened span's start from Matcher (a span_start beside span_score), amend the spec's picking requirement, and add a test row where the first occurrence precedes the match
  - Category: plugins
  - Added: 2026-11-19

  ### Grep rows still pass the other invisible format code points

  - Location: carat/plugins/finder/grep.rb:221 (`format_control?`), security Low (3)
  - Why: the word joiner and invisible operators U+2060 to U+2064, the deprecated format controls U+206A to U+206F, the interlinear annotation marks U+FFF9 to U+FFFB, the tag characters U+E0001 and U+E0020 to U+E007F, and U+180E pass from untrusted file text into grep rows, so a crafted file line could hide characters in a row; they cannot reorder runs or move the path:line prefix, since every bidi embedding, override, isolate, and mark is already replaced.
  - Fix: widen `format_control?` to every Unicode Cf code point a row can carry (add U+2060 to U+2064, U+206A to U+206F, U+FFF9 to U+FFFB, U+180E, and U+E0000 to U+E007F), and add one test row per added range in test/editor_finder_grep.rb.
  - Also: test/editor_finder_grep.rb
  - Category: security
  - Added: 2026-11-20

  ### The grep picker's file reads stay synchronous on the editor thread
  - Location: carat/plugins/finder/grep.rb load (host.read_file per listed file)
  - Why: the byte budget (READ_BUDGET, 16 MiB) bounds the work of one opening but the reads still run on the editor thread; up to 16 MiB is read before the first frame of the picker.
  - Fix: read the files in slices across idle ticks, or lazily on the first typed key, with the cap mark shown while the load runs.
  - Category: plugins
  - Added: 2026-11-23

  From docs/backlog/carat/plugins/finder/matcher.rb.md (3):

  ## The finder's sort key relies on the host's file cap

  - Where: `carat/plugins/finder/matcher.rb` line 25, `INDEX_BITS` 20 (1,048,575 indexes), and `MAX_FILES` of 100,000 in `carat/use_cases/plugins/file_requests.rb` line 20. Quality review of `file-finder`.
  - Why it matters: a cap above `INDEX_ROOM` would silently corrupt the packed keys.
  - Fix outline: say so beside `INDEX_ROOM`, or skip indexes above `INDEX_ROOM` in `Plugin#filter`.
  - Also: carat/use_cases/plugins/file_requests.rb
  - Category: plugins
  - Added: 2026-11-10

  ## Small tidy-ups in the finder and the plugin host

  - Where: `carat/plugins/finder/matcher.rb` line 1 requires `plugin_api.rb` but uses nothing from it; `carat/plugins/finder/plugin.rb` line 29, `OPEN`, names one action used once in `on_action` while the manifest and the other branches spell action names as literals; `carat/use_cases/plugins/plugin_host.rb` line 194, `follow_prompt`, dups the text into `prompt_seen` and `PluginRouter#follow_prompt` dups it again. Quality review of `file-finder`.
  - Why it matters: a dead require, an inconsistent naming of actions, and a second string copy per prompt key.
  - Fix outline: drop the require; drop `OPEN` and compare against the literal (or name every action the same way); dup once, in the router where the value crosses to the plugin.
  - Also: carat/plugins/finder/plugin.rb, carat/use_cases/plugins/plugin_host.rb
  - Category: plugins
  - Added: 2026-11-10

  ### word_at counts every non-ASCII character as a word character
  - Location: carat/plugins/finder/matcher.rb `word_byte?` (bytes of 0x80 or more), used by `word_at`.
  - Why: a typographic quote, a non-breaking space, or CJK punctuation next to a word joins it, so Space f w can put the punctuation on the prompt; the grep picker's whole-word match shares the rule, so changing one alone would make them disagree.
  - Fix: classify code points by Unicode letter and number classes through a table in Matcher for both word_at and the whole-word match, with rows for each class.
  - Category: plugins
  - Added: 2026-11-22

  From docs/queue-feature.md, Pool item 5, the whole line (it leaves the queue; `finder-word`'s two headings are this task's, Space f w and word_at; `panel-surface`'s heading is task 5's):

  5. `finder-word`, `panel-surface` (T2, estimated small each): 3 headings.

  From docs/queue-feature.md, Pool item 12, the whole line (it leaves the queue; sweep note 34 is this task's, note 45 task 2's, and the soft hyphen entry is in docs/sprints/sprint.20261204T221835Z.md):

  12. `bidi-controls` (T3 security Low, estimated small, pushed back 16, reason: its name part is `finder-path-safe`, planned into docs/sprints/sprint.20261203T220601Z.md): sprint-30 sweep notes 34 (finder preview rows), 45 (explorer names, check at HEAD), soft hyphen.

## Task 2: The explorer plugin's backlog is triaged and its live entries fixed, its security entry first

- Source: 3 backlog files, 21 entries: docs/backlog/carat/plugins/explorer/plugin.rb.md (12); docs/backlog/carat/plugins/explorer/tree.rb.md (7); docs/backlog/carat/plugins/explorer/file_icons.rb.md (2); docs/queue-backlog.md Pool item 6's `plugin-host-tidy-b` (its last part, sweep 38, here; it leaves the line, whole in this task's Entry) and docs/queue-feature.md Pool item 12's note 45 (its line in task 1)
- Heading: ## The file tree's cursor drifts when follow expands directories above it; ## The explorer's tokenize walks bytes to find an icon column it already knows; ## The explorer's token table is keyed by whole tree lines; ## The explorer's Tree takes a positional boolean the keyword rule forbids; ## The explorer queries the current window with focus_window; ## The explorer's help restates its keymap; ## The explorer opens left on any side but right; ## The explorer keeps a stale followed path after a directory rename; ## The explorer spells its keys twice; ### The explorer's help is one message line cut at the terminal's width; ### The explorer keeps a deleted directory's expansions and marks (sprint-24 sweep quality); ### the tree's file names reach the scratch buffer without at carat/plugins/explorer/plugin.rb:471 (sprint-30 sweep quality, note 45); ## The explorer's sort downcases both names per comparison; ## The explorer tree takes positional arguments under a silent lint exemption; ### Explorer Tree has a positional constructor; ### The explorer's Tree takes positional arguments (sprint-16 sweep quality); ### Tree takes positional constructor arguments (sprint-20 sweep quality, tree.rb:23); ### carat/plugins/explorer/tree.rb:23: Tree takes positional constructor arguments, the only plugin class (sprint-22 sweep quality); ### Explorer Tree takes positional arguments (sprint-24 sweep quality); ## The explorer keeps an alias of the file-icon groups; ### comment says the buffer tabs share the file-icon table, but at carat/plugins/explorer/file_icons.rb:9 (sprint-32 sweep quality, note 38)
- Where: carat/plugins/explorer/plugin.rb:1 to :784 (784 lines at f2b7a94), its entries citing :16, :202, :420, :444, :471, :516 as of their writing; carat/plugins/explorer/tree.rb:1 to :318 (318 lines at f2b7a94), its entries citing :23, :252 as of their writing; carat/plugins/explorer/file_icons.rb:1 to :23 (23 lines at f2b7a94), its entries citing :9 as of their writing; the features sprint's task 1, explorer-look, holds two former frame_presenter.rb entries on the explorer's current row and touches carat/plugins/explorer/plugin.rb after this sweep; docs/sprints/deferred.md's N3 (two side panels) names carat/plugins/explorer/plugin.rb:715 and stays deferred; the panels sprint (#385) moved the explorer onto the Glass warm grid, so many cited lines moved
- Accepted when: each of the 21 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a plugins_explorer, editor_explorer, or editor_explorer_current_name row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (21):
  From docs/backlog/carat/plugins/explorer/plugin.rb.md (12):

  ## The file tree's cursor drifts when follow expands directories above it

  - Where: `Carat::Plugins::Explorer::Plugin#follow` in `carat/plugins/explorer/plugin.rb`, and the plugin API, whose `move_cursor` request moves only the current window's cursor.
  - Why it matters: while the tree is open but not current, opening a file in another directory expands that directory and inserts lines above the tree's cursor, which then sits on a different entry than before; Neovim's tree plugins move the tree's cursor to the followed file. `:ExplorerFind` and opening the tree put the cursor right, so only the unfocused case drifts.
  - Fix outline: add a request that moves the cursor of a window by number (or of the plugin's scratch window by title) without focusing it, bump the API minor version, and have `follow` put the tree's cursor on the marked row after it refreshes.
  - Category: plugins
  - Added: 2026-10-29

  ## The explorer's tokenize walks bytes to find an icon column it already knows

  - Where: `tokenize` in `carat/plugins/explorer/plugin.rb` (line 143 at `theme-tokens`), which re-decodes the marker's UTF-8 length with a nested ternary and counts spaces to find the icon's column.
  - Why it matters: the plugin already knows the column when it builds the line (1 + 2 * depth), so the byte walk is cleverness the task did not need and a second place to change when the line's layout does.
  - Fix outline: record the icon column beside the group in `tree_lines` (or take it from `Tree`'s depth) and drop the byte walk.
  - Category: plugins
  - Added: 2026-11-05

  ## The explorer's token table is keyed by whole tree lines

  - Where: `tokenize` and the `@line_groups` table in `carat/plugins/explorer/plugin.rb` (lines 139 and 467 at `theme-tokens`), rebuilt by `tree_lines` on every refresh. Periodic quality at 4c65f4e.
  - Why it matters: a line's tokens depend on plugin state instead of the line, though every icon the tree draws has its own glyph in each icon set, so the table is state the plugin need not keep.
  - Fix outline: build a glyph-to-group table once in `activate` from `host.icon` and `FileIcons::GROUPS`, look up the glyph at the icon column in `tokenize`, and drop `@line_groups` and `tree_lines`, together with the byte-walk entry above it. Queued in `carat-palette`.
  - Category: plugins
  - Added: 2026-11-05

  ## The explorer's Tree takes a positional boolean the keyword rule forbids

  - Where: `Tree.new` in `carat/plugins/explorer/plugin.rb` (line 484 at `explorer-folder-toggle`), passing the hidden-files flag positionally, while `test/lint.rb` (line 674) exempts `carat/plugins/` and `carat/plugin_api.rb` from the keyword-constructor check that `CLAUDE.md` states without exception. Periodic quality advisory at 3a99ddd.
  - Why it matters: a bare `true` or `false` at the call site reads as nothing, and the rule and its check disagree, so a reader cannot tell whether plugins must follow it.
  - Fix outline: give `Tree` keyword arguments (root, the hidden-files flag, the ignore list), and state the plugin exemption, or its absence, in `CLAUDE.md` beside the lint rule.
  - Also: test/lint.rb, carat/plugin_api.rb, CLAUDE.md
  - Category: plugins
  - Added: 2026-11-05

  ## The explorer queries the current window with focus_window

  - Where: `carat/plugins/explorer/plugin.rb:202` (periodic quality at 5722559).
  - Why it matters: `host.focus_window(0)` has effects (sets the tab page, re-enters a focused float) but is used as a query.
  - Fix outline: a read-only host request for the current window (Host method, PluginLink override, WindowRequests method, minor version bump) or the window in `PluginApi::Command`, called here.
  - Category: plugins
  - Added: 2026-11-07

  ## The explorer's help restates its keymap

  - Where: `HELP` in `carat/plugins/explorer/plugin.rb` line 16 against its keymap at line 541, at 38628bb (periodic quality). In the backlog items of the queue.
  - Why it matters: a changed key leaves the `?` message wrong.
  - Fix outline: build the help from the keymap lines once, or let `?` show the key hints.
  - Category: plugins
  - Added: 2026-11-09

  ## The explorer opens left on any side but right

  - Where: `carat/plugins/explorer/plugin.rb` line 516 (`side`), and `carat/use_cases/plugins/window_requests.rb` line 70 (`open_scratch`'s `width`, rows for the bottom panel since 2.4, and a failure text restating `PluginApi::SIDES`), at 31919d9. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: `plugin.explorer.side bottom` or a typo silently opens the tree on the left with no problem reported; a parameter named for columns carries rows.
  - Fix outline: pass `bottom` through and report an unknown side, with a row; rename the parameter `size` and build the message from the sides list.
  - Also: carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-09

  ## The explorer keeps a stale followed path after a directory rename

  - Where: `finish_rename` in `carat/plugins/explorer/plugin.rb` line 420, against `Tree#moved` in `tree.rb` line 107; the duplicate `tree.mark(@followed)` in `show_tree` line 186, at 5e4c140. Periodic quality. Queue item 38 (explorer).
  - Why it matters: renaming the open file's directory leaves the old, missing path marked and revealed until a focus event; the mark has two owners.
  - Fix outline: apply the prefix rule to `@followed` or set it from `tree.marked`, drop the duplicate mark, with an `editor_explorer` row.
  - Category: plugins
  - Added: 2026-11-09

  ## The explorer spells its keys twice

  - Where: `carat/plugins/explorer/plugin.rb:16` (`HELP`) against `:541` (its keymap).
  - Why it matters: a changed key drifts from the help; the tree keymap takes no configuration line, unlike manifest bindings.
  - Fix outline: build the help from the keymap lines and record in `docs/plugins.md` whether a scratch keymap takes configuration. Backlog batch: editing and keymap copies.
  - Also: docs/plugins.md
  - Category: plugins
  - Added: 2026-11-10

  ### The explorer's help is one message line cut at the terminal's width

  - Location: `carat/plugins/explorer/plugin.rb:16` and `:249`.
  - Why: `?` prints every key on the message row and loses the end at 80 columns (`... d delet`), so `R`, `H`, `-`, `C`, and `q` are never shown (ux-pass review finding 4). Reproduction: start in an empty folder, `<Space>e`, `?`, `openspec/changes/archive/*-ux-pass/screens/empty-explorer-help.txt`.
  - Fix: show the help as a bordered float like the key-hint menu, one key per row, closed by `<Esc>`, `q`, or `?`.
  - Category: plugins
  - Added: 2026-11-15

  ### The explorer keeps a deleted directory's expansions and marks (sprint-24 sweep quality)

  - Location: `carat/plugins/explorer/plugin.rb:444`
  - Why: finish_delete collapses only the deleted path, so a directory later made there reopens with its old subdirectories expanded.
  - Fix: a `Tree#forget(path)` dropping the path, every key under it, and its marks, with a test in `test/plugins_explorer.rb`.
  - Also: test/plugins_explorer.rb
  - Category: plugins
  - Added: 2026-11-21

  ### the tree's file names reach the scratch buffer without at carat/plugins/explorer/plugin.rb:471 (sprint-30 sweep quality, note 45)

  - Location: carat/plugins/explorer/plugin.rb:471
  - Why: security, unexamined: the tree's file names reach the scratch buffer without the bidirectional and zero-width mapping the finder applies through SafeText; for the security reviewer
  - Fix: judge the point named in Why against the code; fix it with a test or record why it holds
  - Category: plugins
  - Added: 2026-11-23

  From docs/backlog/carat/plugins/explorer/tree.rb.md (7):

  ## The explorer's sort downcases both names per comparison

  - Where: `sorted` in `carat/plugins/explorer/tree.rb` line 252 at 847851d. Periodic quality. Queue item: backlog items, the explorer.
  - Why it matters: about 2n log n strings per listing on every tree build.
  - Fix outline: compute each lowercase key once and sort by it.
  - Category: plugins
  - Added: 2026-11-09

  ## The explorer tree takes positional arguments under a silent lint exemption

  - Where: `Tree#initialize` in `carat/plugins/explorer/tree.rb` line 23; the plugins exemption in `test/lint.rb` line 1185. Periodic quality at e49f63d.
  - Why it matters: CLAUDE.md requires keyword constructors and states no plugin exemption.
  - Fix outline: keyword arguments at the constructor and its callers, then drop or document the exemption. Queue item: Backlog batches.
  - Also: test/lint.rb, CLAUDE.md
  - Category: plugins
  - Added: 2026-11-10

  ### Explorer Tree has a positional constructor

  - Location: carat/plugins/explorer/tree.rb:23, plugin.rb:484 (sweep, quality).
  - Why: the one plugin behavior class without keywords, which lint misses since it exempts plugins (test/lint.rb:1188).
  - Fix outline: initialize(root:, show_hidden:, ignore:) with its signature.
  - Also: test/lint.rb
  - Category: plugins
  - Added: 2026-11-17

  ### The explorer's Tree takes positional arguments (sprint-16 sweep quality)

  - Location: carat/plugins/explorer/tree.rb:23, exemption at test/lint.rb:1195.
  - Why: the only positional constructor under carat/, against CLAUDE.md's keyword rule; @nodes is Array[untyped] though it holds Node.
  - Fix outline: Tree.new(root:, show_hidden:, ignore:) with an Array[Node] pin, and drop the exemption or state it in CLAUDE.md.
  - Also: test/lint.rb, CLAUDE.md
  - Category: plugins
  - Added: 2026-11-18

  ### Tree takes positional constructor arguments (sprint-20 sweep quality, tree.rb:23)

  - Location: `carat/plugins/explorer/tree.rb:23`
  - Why: Tree takes positional constructor arguments (root, show_hidden, ignore) while CLAUDE.md Coding conventions requires required keywords for behavior classes; test/lint.rb:1195 exempts carat/plugins/ from the constructor rule, which CLAUDE.md does not say
  - Fix: initialize(root:, show_hidden:, ignore:) with a keyword signature at its one call site (explorer/plugin.rb:488), or document the plugin exemption in CLAUDE.md
  - Also: CLAUDE.md, test/lint.rb
  - Category: plugins
  - Added: 2026-11-19

  ### carat/plugins/explorer/tree.rb:23: Tree takes positional constructor arguments, the only plugin class (sprint-22 sweep quality)

  - Location: `carat/plugins/explorer/tree.rb:23`
  - Why: Tree takes positional constructor arguments, the only plugin class that does (Node and Tokenizer take keywords), and test/lint.rb:1354 exempts the plugins layer from the keyword-constructor rule, which CLAUDE.md does not mention
  - Fix: Tree.new(root:, show_hidden:, ignore:) in plugin.rb:488 and test/plugins_explorer.rb:65, then either drop the plugin exemption or document it
  - Also: test/lint.rb, CLAUDE.md, test/plugins_explorer.rb
  - Category: plugins
  - Added: 2026-11-20

  ### Explorer Tree takes positional arguments (sprint-24 sweep quality)

  - Location: `carat/plugins/explorer/tree.rb:23`
  - Why: behavior classes take required keyword arguments.
  - Fix: `initialize(root:, show_hidden:, ignore:)` and update the callers.
  - Category: plugins
  - Added: 2026-11-21

  From docs/backlog/carat/plugins/explorer/file_icons.rb.md (2):

  ## The explorer keeps an alias of the file-icon groups

  - Where: `GROUPS = Carat::PluginApi::FileIcons::GROUPS` in `carat/plugins/explorer/file_icons.rb` (line 12 at `bars`), and `carat/plugins/explorer/plugin.rb` (line 455) repeating `group_of` as `FileIcons::GROUPS[icon].to_s`. Quality advisory of `bars`.
  - Why it matters: an alias kept for one caller and a copy of the API's lookup are two more places to change when the groups do.
  - Fix outline: call `PluginApi::FileIcons.group_of` in the explorer, drop the alias, and drop the `Carat::` prefix, which `PluginApi` resolves without.
  - Also: carat/plugins/explorer/plugin.rb
  - Category: plugins
  - Added: 2026-11-05

  ### comment says the buffer tabs share the file-icon table, but at carat/plugins/explorer/file_icons.rb:9 (sprint-32 sweep quality, note 38)
  - Location: carat/plugins/explorer/file_icons.rb:9
  - Why: comment says the buffer tabs share the file-icon table, but tabs draw no file icon since tab-name-parent (tab_bar.rb header, plugin_api.rb:422)
  - Fix: drop that clause
  - Category: quality

  From docs/queue-backlog.md, Pool item 6, its `plugin-host-tidy-b` part (sweep 38, file_icons.rb's note 38 entry, its last part; it leaves the line, `render-tidy-b` going to task 3, `recent-files-tidy` to task 4, and `config-trust-tidy` staying), the line whole as it stood:

  6. `config-trust-tidy` (T3 security Low (4), estimated large, pushed back 5, reason: the user's UI track, critical d carat/domain/config.rb; its two config.rb headings, the destructive project bindings and trusted_roots, planned into docs/sprints/sprint.20261204T215000Z.md); `plugin-host-tidy-b` (sweep 38; its 37 planned into docs/sprints/sprint.20261204T002453Z.md, its 35 and 36 into docs/sprints/sprint.20261204T215001Z.md, 86 into docs/sprints/sprint.20261204T221834Z.md, 87 into docs/sprints/sprint.20261204T221835Z.md), `render-tidy-b`, `recent-files-tidy` (T6, estimated medium each).
  From docs/queue-feature.md, Pool item 12, its sweep note 45 (explorer names, this task's; the line whole is in task 1's Entry)

## Task 3: The status slots', start art's, float window's, and diagnostic's backlog is triaged and its live entries fixed, the progress title first

- Source: 4 backlog files, 17 entries: docs/backlog/carat/domain/status_slots.rb.md (6); docs/backlog/carat/domain/start_art.rb.md (5); docs/backlog/carat/domain/float_window.rb.md (4); docs/backlog/carat/domain/diagnostic.rb.md (2); docs/queue-backlog.md Pool item 3, `render-tidy-c` (StartArt's 4 headings here; it leaves the queue, whole in this task's Entry), and Pool item 6's `render-tidy-b` (its two StartArt headings here; it leaves the line, whole in task 2's Entry)
- Heading: ## The status bar's branch slot has no writer; ## StatusSlots counts an error in a needless branch; ## A server's progress title is stored raw and copied per report; ### StatusSlots#set_lsp reports a change on every empty-name call; ### StatusSlots lsp_label is no longer read by the bar; ### lsp_label and StatusSlots.label are drawn nowhere since #321 (the at carat/domain/status_slots.rb:18 (sprint-30 sweep quality, note 32); ## StartArt#paint clamps a step no caller passes out of range; ## StartArt.from_plain bends the from_x naming; ## StartArt's LAST restates FRAMES - 1; ## StartArt's LEGEND and PLAIN_GLYPHS spell characters as decimal codes; ### First-use hints wait for the start screen's logo animation; ### Quality advisory: text_room border parameter is always true (carat/domain/float_window.rb:46); ### Quality advisory: place computes frame_width twice (carat/domain/float_window.rb:80); ## menu-hints quality advisory at carat/domain/float_window.rb:16; ## Cursor-anchored floats lose two columns to the centered-float margin; ## The diagnostic severities are mapped in five files; ## The diagnostics display leaves out navigation, the full text, and colors
- Where: carat/domain/status_slots.rb:1 to :234 (234 lines at f2b7a94), its entries citing :18, :47, :60 as of their writing; carat/domain/start_art.rb:1 to :285 (285 lines at f2b7a94), its entries citing :67 as of their writing; carat/domain/float_window.rb:1 to :184 (184 lines at f2b7a94), its entries citing :16, :46, :54, :80 as of their writing; carat/domain/diagnostic.rb:1 to :25 (25 lines at f2b7a94); docs/sprints/deferred.md's L11 (the sidebar head drops the branch) stays deferred, and a fix here that also closes it says so in the design; the motion sprint (docs/sprints/sprint.20261205T113104Z.md), task 5, reveals the gem after this sweep, so start_art.rb's live entries are fixed against today's frames
- Accepted when: each of the 17 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a row in the class's own domain test (domain_start_gem, domain_float_layer, or a test file of its own), or an adapters_status_bar, editor_start_screen, or editor_floats row for what it draws (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 4 backlog files (17):
  From docs/backlog/carat/domain/status_slots.rb.md (6):

  ## The status bar's branch slot has no writer

  - Where: `carat/domain/status_slots.rb` (line 8 at `bars`) and the `BRANCH` path of `carat/adapters/status_bar.rb`. Quality advisory of `bars`; `lsp-diagnostics` writes the lsp slot and `diagnostics-display` the diagnostics counts.
  - Why it matters: nothing in the code writes the branch, so this code is reachable only from tests until the git change fills it.
  - Fix outline: the change that shows the git branch fills `branch`. If it is dropped from the queue, remove the slot and its path with their test rows.
  - Also: carat/adapters/status_bar.rb
  - Category: editor
  - Added: 2026-11-07

  ## StatusSlots counts an error in a needless branch

  - Where: `count_diagnostics` in `carat/domain/status_slots.rb` (line 65 at 38d8c47). Quality advisory at `diagnostics-display`, reported twice.
  - Why it matters: `error?` is `severity == 1`, so both arms add one to `counts[severity]`; the branch reads as if errors were counted apart.
  - Fix outline: drop the `if` and keep `counts[diagnostic.severity] += 1`.
  - Category: editor
  - Added: 2026-11-07

  ## A server's progress title is stored raw and copied per report

  - Where: `carat/domain/status_slots.rb` line 60, fed from `carat/adapters/json_rpc_language_gateway.rb` line 1038, at 31919d9. Periodic security Low (3). Queue item `lsp-client-tidy`.
  - Why it matters: a `$/progress` begin title up to the 8 MiB body limit is kept whole and joined with every later report's message before it is cut, so a hostile server costs a multi-megabyte copy per report, up to 64 per tick.
  - Fix outline: store the title already cut to the progress limit, with a `test/adapters_language_gateway.rb` row for an oversized title.
  - Also: carat/adapters/json_rpc_language_gateway.rb, test/adapters_language_gateway.rb
  - Category: security
  - Added: 2026-11-09

  ### StatusSlots#set_lsp reports a change on every empty-name call

  - Location: carat/domain/status_slots.rb:47 (sweep, quality).
  - Why: it stores :none for an empty name but compares the given state, so each call answers changed and asks for a redraw.
  - Fix outline: normalize the state before the comparison.
  - Category: editor
  - Added: 2026-11-17

  ### StatusSlots lsp_label is no longer read by the bar
  - Location: `carat/domain/status_slots.rb` (`lsp_label`, `label`), `test/adapters_language_gateway.rb:179`
  - Why: the status bar draws the name, a dot, and `hint(state)` from `lsp_name` and `lsp_state`, so the record member and its state words are read only by the gateway tests and `set_lsp`'s change check.
  - Fix: assert `lsp_state`, `hint`, and the progress percent in the gateway tests, then drop `lsp_label` and `label` from the record.
  - Also: test/adapters_language_gateway.rb
  - Category: editor
  - Added: 2026-11-23

  ### lsp_label and StatusSlots.label are drawn nowhere since #321 (the at carat/domain/status_slots.rb:18 (sprint-30 sweep quality, note 32)

  - Location: carat/domain/status_slots.rb:18
  - Why: lsp_label and StatusSlots.label are drawn nowhere since #321 (the bar draws lsp_name, a dot, and StatusSlots.hint), yet set_lsp still builds a label string per call and the class comment (lines 10-12) still says it is the label the bar draws; only test/editor_lsp.rb and test/adapters_language_gateway.rb read it
  - Fix: drop the lsp_label member and label, compare name, state, and percent in set_lsp, and have the tests print lsp_name and lsp_state, or keep label as a test-only formatter and correct the comment
  - Also: test/editor_lsp.rb, test/adapters_language_gateway.rb
  - Category: editor
  - Added: 2026-11-23

  From docs/backlog/carat/domain/start_art.rb.md (5):

  ## StartArt#paint clamps a step no caller passes out of range

  - Where: the two clamp lines of `paint` in `carat/domain/start_art.rb` (line 167 at `start-screen`); `StartScreen` only ever holds a step in 0..LAST. Quality review of `start-screen`.
  - Why it matters: defensive code no caller needs hides the invariant `StartScreen` keeps.
  - Fix outline: drop the two clamp lines.
  - Category: editor
  - Added: 2026-11-05

  ## StartArt.from_plain bends the from_x naming

  - Where: `StartArt.from_plain(bool)` in `carat/domain/start_art.rb` (line 73 at `start-screen`), while the archived change's `design.md` and task 3.1 call it `StartArt.build(plain)`. Quality review of `start-screen`.
  - Why it matters: `from_x` names a conversion from an x value, and a flag is not one, so the name misleads and the design record disagrees with the code.
  - Fix outline: rename it to `build(plain)` at its call sites and tests.
  - Category: editor
  - Added: 2026-11-05

  ## StartArt's LAST restates FRAMES - 1

  - Where: `LAST = 5` in `carat/domain/start_art.rb` (line 105 at `start-screen`), which `StartScreen`, `paint`, and `from_plain` rely on beside `FRAMES`. Periodic quality at 5ac9674.
  - Why it matters: two constants to keep in step; a frame added to one and not the other paints past the table or never shows the last frame.
  - Fix outline: derive `LAST` from `FRAMES`.
  - Category: editor
  - Added: 2026-11-05

  ## StartArt's LEGEND and PLAIN_GLYPHS spell characters as decimal codes

  - Where: `LEGEND` and `PLAIN_GLYPHS` in `carat/domain/start_art.rb` (line 130 at `start-screen`), arrays of byte codes such as 47 and 92, while `GEM` is strings read with `getbyte`. Periodic quality at 5ac9674.
  - Why it matters: the legend the `GEM` comment describes cannot be read against the table, so a glyph change is checked by decoding numbers.
  - Fix outline: hold both as strings read with `getbyte`, as `GEM` is.
  - Category: editor
  - Added: 2026-11-05

  ### First-use hints wait for the start screen's logo animation

  - Location: `carat/domain/start_art.rb:67` (the hints), `carat/adapters/input_controller.rb:150` (the animation).
  - Why: for about 0.6 s the first screen shows a single dot and no hint, the one thing a first-time user needs (ux-pass review finding 1). Reproduction: start `carat` with no file and read the screen within 100 ms, `openspec/changes/archive/*-ux-pass/screens/start-early.txt` against `start-late.txt` and `first-start.txt`.
  - Fix: draw the name and the three hint lines in the first frame and animate only the logo.
  - Also: carat/adapters/input_controller.rb
  - Category: editor
  - Added: 2026-11-15

  From docs/backlog/carat/domain/float_window.rb.md (4):

  ### Quality advisory: text_room border parameter is always true (carat/domain/float_window.rb:46)

  - Location: carat/domain/float_window.rb:46
  - Why: speculative generality; text_room's border parameter is true at every production caller (palette, hover, signature, definition, key hints), only the test passes false.
  - Fix: drop the parameter, text_room(cols, style), or pass the spec's border from the caller.
  - Category: editor
  - Added: 2026-11-14

  ### Quality advisory: place computes frame_width twice (carat/domain/float_window.rb:80)

  - Location: carat/domain/float_window.rb:80
  - Why: place computes FloatWindow.frame_width(edge) twice beside side = edge + PAD.
  - Fix: compute frame = FloatWindow.frame_width(edge) once and use it for the width cut and the shift.
  - Category: editor
  - Added: 2026-11-14

  ## menu-hints quality advisory at carat/domain/float_window.rb:16

  Location: `carat/domain/float_window.rb:16`. Why: docs currency; the `centered` member's comment names the palette as the centered float, and the key hints panel now sets `centered` too. Fix outline: name the palette and the key hints.
  - Category: editor
  - Added: 2026-11-14

  ## Cursor-anchored floats lose two columns to the centered-float margin

  - Where: `text_room` in `carat/domain/float_window.rb:54`, called by `ShowHover`, `ShowSignature`, and `OpenDefinitionFloat`. Sprint-3 quality review.
  - Why it matters: `text_room` always subtracts twice the margin, but cursor-anchored floats get no margin from `place`, so they come out two columns narrower than the screen allows, against the comment "Every float sized to the screen asks this".
  - Fix outline: size by the float's anchor, or document that cursor floats give up the two columns, with a hover row at the screen's width. Queue item `hover-tidy`.
  - Category: editor
  - Added: 2026-11-14

  From docs/backlog/carat/domain/diagnostic.rb.md (2):

  ## The diagnostic severities are mapped in five files

  - Where: `carat/domain/diagnostic.rb` (line 8 at fb09c6b) holds the LSP severity numbers 1 to 4, while their meaning is spread over the icon names in `JsonRpcLanguageGateway#apply` (`carat/adapters/json_rpc_language_gateway.rb` line 443), `glyphs[severity - 1]` in `Buffer#set_diagnostics` (`carat/domain/buffer.rb` line 304), `FramePresenter.diagnostic_group` (`carat/adapters/frame_presenter.rb` line 956), the four `paint_count` calls and the group chain of `StatusBar` (`carat/adapters/status_bar.rb` lines 228 to 231 and 281 to 284), and the counts index of `StatusSlots#count_diagnostics`. Periodic quality at fb09c6b.
  - Why it matters: a fifth severity or a reordered icon set must be changed in each of the five places, and nothing fails when one is missed.
  - Fix outline: named severity constants on `Diagnostic` and one domain table of icon name and highlight group by severity, read by the gateway, the buffer, the presenter, and the bar. Queued in `diagnostics-tidy`.
  - Also: carat/adapters/json_rpc_language_gateway.rb, carat/domain/buffer.rb, carat/adapters/frame_presenter.rb, carat/adapters/status_bar.rb
  - Category: ide
  - Added: 2026-11-07

  ## The diagnostics display leaves out navigation, the full text, and colors

  - Where: `diagnostics-display` (`Buffer#set_diagnostics`, `FramePresenter#paint_diagnostic`). Left out of the change by its proposal.
  - Why it matters: Neovim users expect `]d` and `[d` to move between diagnostics and a float with the full message of several lines; the signs are drawn in the one `SignColumn` group, not in `DiagnosticSignError` and its siblings, so an error and a hint differ only by glyph; signs keep the icon set in force when they were published until the next publish.
  - Fix outline: two motions over the buffer's marks bound in the five modes; a float showing the message; a group per mark in `SignLayer`, compared in `PaintedRows`; signs redrawn when `icons` changes. Each with a table row.
  - Rechecked: at the backlog-sweep delivery: a group per sign is done (each sign takes the group of its icon, DiagnosticError and its siblings, docs/compatibility.md), while `]d` and `[d` and the float with the full message stand; moved here from the general backlog, since the marks and the signs are this file's diagnostics.
  - Category: ide
  - Added: 2026-11-07

  From docs/queue-backlog.md, Pool item 3, the whole line (it leaves the queue; StartArt's 4 headings are this task's, the illegal-bytes heading is in docs/sprints/sprint.20261204T221835Z.md):

  3. `render-tidy-c` (T6, estimated medium, Presenters): StartArt's 4 headings; illegal bytes as hex markers.

  From docs/queue-backlog.md, Pool item 6, its `render-tidy-b` part (its two StartArt headings, paint and from_plain, are this task's; its illegal-bytes and of_char headings are in docs/sprints/sprint.20261204T221835Z.md, and code_of now delegates to Utf8.code_of at carat/domain/display_width.rb:42; it leaves the line, whose whole text is in task 2's Entry)

## Task 4: The editor assembly's backlog is triaged and its live entries fixed, the state directory check first

- Source: 1 backlog file, 11 entries: docs/backlog/carat/adapters/editor_assembly.rb.md (11); docs/queue-backlog.md Pool item 1, `assembly-tidy` (it leaves the queue, whole in this task's Entry), and Pool item 6's `recent-files-tidy` (two of its headings here, one in task 12; it leaves the line, whole in task 2's Entry)
- Heading: ## The completion close use case is shared through a local; ## EditorAssembly names the gateway without requiring it; ### The assembly grows with every feature (architecture-review M5); ### EditorAssembly names the loaded config value; ### Ragged wiring comment around HandleKey in EditorAssembly; ### carat/adapters/editor_assembly.rb:406: the wiring ledger repeats what lint already checks: each (sprint-22 review quality); ### The LSP command handlers take services positionally (sprint-24 sweep quality); ### Domain::Options.shipped parses the embedded defaults a second time at at carat/adapters/editor_assembly.rb:509 (sprint-26 sweep quality, note 10); ### Two editors ending together share one temporary state file name; ### make_state_directories skips a state directory that exists (exist?) without at carat/adapters/editor_assembly.rb:723 (sprint-30 sweep quality, note 20); ## The state file is written through a link and without a lock
- Where: carat/adapters/editor_assembly.rb:1 to :804 (804 lines at f2b7a94), its entries citing :191, :325, :327, :336, :406, :429, :502, :509, :723 as of their writing; carat/adapters/editor_assembly.rb is on the overlap rule's shared list, so a running delivery may touch it too, and each fix here rebases onto it
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_assembly or adapters_editor_assembly_close row, or a test/lint.rb row for a wiring rule (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (11):
  From docs/backlog/carat/adapters/editor_assembly.rb.md (11):

  ## The completion close use case is shared through a local

  - Where: `close_completion` in `carat/adapters/editor_assembly.rb` line 336 at b0dd342, shared by `ShowCompletion` (338), `AcceptCompletion` (344), and `CompletionHandler` (413). Periodic quality, blocking. Queued in `completion-tidy`. Raised again at ce6abdb (periodic quality), with `open_popup` (`editor_assembly.rb:429`, beside `close_completion` at 398) shared the same way: assembly readers for both, asserted per holder in `test/adapters_assembly.rb`.
  - Why it matters: CLAUDE.md asks everything shared to be kept in an assembly reader so the assembly test checks every holder; only `show_completion.close_completion` is checked.
  - Fix outline: keep it in a reader and assert that the other two holders hold that one object.
  - Also: test/adapters_assembly.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-07

  ## EditorAssembly names the gateway without requiring it

  - Where: `carat/adapters/editor_assembly.rb` line 327 at 3895e21, resolving only through the order of `carat.rb` lines 314 and 322. Periodic quality advisory. Queue item 39 (require orders).
  - Why it matters: every other collaborator is required in the file; a reorder of `carat.rb` breaks it.
  - Fix outline: add `require_relative "json_rpc_language_gateway"` with the other adapter requires.
  - Also: carat.rb
  - Category: editor
  - Added: 2026-11-09

  ### The assembly grows with every feature (architecture-review M5)

  Location: `carat/adapters/editor_assembly.rb` (582 lines), whose `initialize` builds every record and use case. Why: it is the one wiring place by design, but one long constructor makes a feature's wiring hard to find and review. Fix outline: group construction into a private method per feature (language services, discovery, plugins), keeping the readers and the one-instance rule `test/adapters_assembly.rb` checks.
  - Also: test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-15

  ### EditorAssembly names the loaded config value

  - Location: carat/adapters/editor_assembly.rb:325 (sweep, quality).
  - Why: the loaded Domain::Config is named value across about 175 lines.
  - Fix outline: rename it loaded_config.
  - Category: editor
  - Added: 2026-11-17

  ### Ragged wiring comment around HandleKey in EditorAssembly
  - Location: carat/adapters/editor_assembly.rb:191
  - Why: the edited comment reads 'registered afterwards, after HandleKey, which :normal receives, the core ex commands before the', a broken wrap with stacked clauses that leaves a short ragged line, reported by two review passes, merged here.
  - Fix: rewrap the paragraph and say HandleKey is built before the ex handlers because :normal receives it.
  - Category: editor
  - Added: 2026-11-18

  ### carat/adapters/editor_assembly.rb:406: the wiring ledger repeats what lint already checks: each (sprint-22 review quality)

  - Location: `carat/adapters/editor_assembly.rb:406`
  - Why: the wiring ledger repeats what lint already checks: each @wiring.record names the same assembly instance variable the construction passes, and lint (test/lint.rb holder_problems, ledger_records) checks the record against the construction and the holder's @slot = slot, so held(holder, slot).equal?(a.slot) in test/adapters_assembly.rb compares the assembly's own ivar with its own reader and cannot fail at run time, while adding about 40 record lines and a ledger built on every production start (duplication, speculative generality)
  - Fix: either drop WiringLedger and have lint check that the construction passes the assembly's shared ivar for each shared keyword, or keep holder readers as before
  - Also: test/lint.rb, test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-20

  ### The LSP command handlers take services positionally (sprint-24 sweep quality)

  - Location: `carat/adapters/editor_assembly.rb:502`
  - Why: LspStartCommandHandler.register and LspRestartCommandHandler.register take `@services` positionally while every other register call takes keywords.
  - Fix: a `services:` keyword in both.
  - Category: editor
  - Added: 2026-11-21

  ### Domain::Options.shipped parses the embedded defaults a second time at at carat/adapters/editor_assembly.rb:509 (sprint-26 sweep quality, note 10)

  - Location: carat/adapters/editor_assembly.rb:509
  - Why: Domain::Options.shipped parses the embedded defaults a second time at startup, built inline rather than kept in a reader, and lines 515-516 hand services to LspStartCommandHandler and LspRestartCommandHandler positionally where every other register takes keywords
  - Fix: build the shipped options once into a reader, and take services: as a keyword
  - Category: editor
  - Added: 2026-11-22

  ### Two editors ending together share one temporary state file name
  - Location: `carat/adapters/editor_assembly.rb`, `save_recent_files` (the `recent_files.tmp` beside the state file)
  - Why: the private write removes a leftover temporary file and then creates it exclusively, so two editors ending at the same moment can remove each other's file or fail the create, and one list is lost; the list is a convenience and every failure is skipped, so nothing breaks, but the later list may not be the one kept.
  - Fix: name the temporary file by the process id, or take an advisory lock on the state directory around the write.
  none
  - Category: editor
  - Added: 2026-11-23

  ### make_state_directories skips a state directory that exists (exist?) without at carat/adapters/editor_assembly.rb:723 (sprint-30 sweep quality, note 20)

  - Location: carat/adapters/editor_assembly.rb:723
  - Why: possible security point, not examined: make_state_directories skips a state directory that exists (exist?) without checking it is not a symbolic link; for the security reviewer
  - Fix: judge the point named in Why against the code; fix it with a test or record why it holds
  - Category: editor
  - Added: 2026-11-23

  ## The state file is written through a link and without a lock
  - Location: carat/use_cases/files/save_recent_files.rb
  - Why: `FilePort#write` follows a symbolic link at the state file and two editors ending together leave the later one's list. The file is in the user's own home and holds a convenience list, so neither loses anything that matters.
  - Fix: write a temporary file and rename it over the state file, and merge the file's current paths with the list at save.
  - Rechecked: at the backlog-sweep delivery: the link half is fixed, since save_recent_files writes a temporary file of mode 0600 and renames it over the state file, never through a link; the merge of the file's current paths with the list at save stands; moved here from the general backlog, since save_recent_files is this file's method.
  - Category: design
  - Added: 2026-11-23

  From docs/queue-backlog.md, Pool item 1, the whole line (it leaves the queue; its make_state_directories, completion close, gateway require, and config value headings are this task's; its 2 labels are in docs/sprints/sprint.20261204T221836Z.md task 1 and its bin/carat.rb:43 part in docs/sprints/sprint.20261204T221835Z.md):

  1. `assembly-tidy` (T6, estimated medium, Assembly): `editor_assembly.rb:725` make_state_directories skips a file; completion close local, gateway require, config value name, 2 labels; 5 headings (its bin/carat.rb:43 part, sweep 17, planned into docs/sprints/sprint.20261204T221835Z.md).

  From docs/queue-backlog.md, Pool item 6, its `recent-files-tidy` part (recent-files-persist's headings: the shared temporary state file and the state directory link check here, the Host#recent_files comment in task 12, the relative path against a later base in docs/sprints/sprint.20261204T002453Z.md; it leaves the line, whose whole text is in task 2's Entry)

## Task 5: The frame presenter's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 42 entries: docs/backlog/carat/adapters/frame_presenter.rb.md (42); docs/queue-feature.md Pool item 1, `sidebar-head-tidy` (it leaves the queue, whole in this task's Entry), Pool item 5's `panel-surface` (its line in task 1), and docs/queue-backlog.md Pool item 8's `domain-tidy` note 41 (its line in task 10)
- Heading: ## Slot headers mark the shown view by title; ## The presenter and explorer comments omit the slots; ## FramePresenter's class comment breaks its wrap width; ## The notice painter's comments and narrow guard; ## Feedback's naming, wrap, and plugin docs drift; ## FramePresenter keeps two dead width wrappers; ## The visual cursor cell ignores documentation styles; ## A styled float row reads its line and decoded tokens twice; ## Float borders keep their colors under NO_COLOR; ## The frame presenter's class comment wraps unevenly (float-placement, quality advisory); ### Quality: the slot header's shown view shares the accent without a word in the docs, carat/adapters/frame_presenter.rb:916; ### FramePresenter#call is 116 lines; ## Quality: the ascii icon set is tested three times in carat/adapters/frame_presenter.rb:266; ### The frame presenter still paints floats, menus, and messages itself (architecture-review M2); ### Insert mode is shown twice, in the pill and on the message row; ### The completion popup is the only float without a border; ### FramePresenter compares the float key twice in a row; ### A notice box covers the whole row on narrow screens; ### The Visual cursor cell loses a documentation buffer's markup; ### FramePresenter exposes test-only wrappers; ### Replace mode shows no mode message; ### Class comments in the UI adapters are ragged; ### Replace mode shows no mode message (sprint-16 sweep quality); ### FramePresenter's public surface is wider than its callers (sprint-16 sweep quality); ### The bracket pair key multiplies by a bare number (sprint-19 review quality); ### frame_presenter class comment leaves a short line; ### Find_pair bounds the search by window.top + window.height buffer lines, (sprint-20 sweep quality, frame_presenter.rb:1203); ### The message row still shows the visual mode indicators the pill already shows; ### carat/adapters/frame_presenter.rb:1203: find_pair bounds the MatchParen search by window.top + window.height (sprint-22 sweep quality); ### A token span on a float's selected row leaves a NormalFloat hole in the PmenuSel bar; ### The frame presenter's guide local packs the marks bit (sprint-24 review quality); ### 1469 lines and 60 methods paint windows, headers, winbars at carat/adapters/frame_presenter.rb:1 (sprint-26 sweep quality, note 35); ### float_key is read before build_key fills it at carat/adapters/frame_presenter.rb:246 (sprint-27 review quality, note 6); ### The bottom panel is not on the darker surface; ### Two comments overflow the wrap width at carat/adapters/frame_presenter.rb:45 (sprint-29 review quality); ### Match highlighting still walks the matches left of the horizontal scroll; ### paint_row takes 17 positional parameters (paint_window at 571 takes at carat/adapters/frame_presenter.rb:817 (sprint-30 sweep quality, note 41); ### FramePresenter repeats Slot#headed?'s left-sidebar rule at carat/adapters/frame_presenter.rb:765 (sprint-31 review quality); ### FramePresenter reads the branch through the status bar at carat/adapters/frame_presenter.rb:715 (sprint-31 review quality); ### public display_col and display_width wrap Domain::DisplayWidth, used only at line at carat/adapters/frame_presenter.rb:334 (sprint-32 sweep quality, note 41); ### The marked-row test repeats the mark test beside it at carat/adapters/frame_presenter.rb:642 (sprint-32 review quality); ## Small surface and wording tidy of the sweep (sprint-14 sweep quality)
- Where: carat/adapters/frame_presenter.rb:1 to :1463 (1463 lines at f2b7a94), its entries citing :1, :27, :40, :43, :45, :57, :90, :200, :236, :246, :266, :299, :318, :320, :334, :429, :460, :507, :639, :642, :661, :682, :691, :715, :717, :742, :765, :817, :872, :916, :1203, :1246, :1255, :1256, :1260 as of their writing; docs/sprints/deferred.md's L11 (the sidebar head drops the branch, :730 and :766) and N9 (no [n/m] count, :1216) stay deferred; the features sprint's task 1 holds two former entries of this file (the nerd set's current marker, the current row's icon colour); the chrome, floats, and panels sprints (#381, #382, #385) and code bands (#386) rewrote much of this file, so many entries may close as gone
- Accepted when: each of the 42 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_frame_presenter row, or a row of the float, panel, or editor test that draws through it (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (42):
  From docs/backlog/carat/adapters/frame_presenter.rb.md (42):

  ## Slot headers mark the shown view by title

  - Where: `carat/adapters/frame_presenter.rb` line 717 and `Slot#add_view` in `carat/domain/slot.rb` line 84, at b76b722. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: views are listed and marked by title only, so two plugins opening views with the same title in one slot show one header entry.
  - Fix outline: record each view by owner and title, or by buffer, and mark the shown one by identity, with an `editor_slots` row of two plugins sharing a title.
  - Also: carat/domain/slot.rb
  - Category: editor
  - Added: 2026-11-09

  ## The presenter and explorer comments omit the slots

  - Where: the class comment of `carat/adapters/frame_presenter.rb` line 27 and `carat/plugins/explorer/plugin.rb` line 7, at b76b722. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: the presenter comment lists every frame part but not the slot header rows `paint_headers` adds, and the explorer still calls its tree a fixed-width side window though it opens in a sidebar slot.
  - Fix outline: add a sentence on the slot headers and say left or right sidebar slot in the explorer comment.
  - Also: carat/plugins/explorer/plugin.rb
  - Category: editor
  - Added: 2026-11-09

  ## FramePresenter's class comment breaks its wrap width

  - Where: the class comment of `carat/adapters/frame_presenter.rb` line 40 at the `breadcrumbs` change; quality advisory of `breadcrumbs`.
  - Why it matters: the edit left a three-word line mid-sentence, which reads as a broken paragraph.
  - Fix outline: rewrap the paragraph.
  - Category: editor
  - Added: 2026-11-09

  ## The notice painter's comments and narrow guard

  - Where: `carat/adapters/frame_presenter.rb` line 429 (a comment line not wrapped like its block) and line 439 (the `cols < NOTICE_NARROWEST` guard after the widths it makes moot), and `carat/domain/editor_state.rb` line 13 (an unwrapped comment line), at the `feedback` change. Quality advisory of `feedback`.
  - Why it matters: style drift and widths computed for nothing on a narrow screen.
  - Fix outline: rewrap both comments and move the guard to the top of `add_notice_boxes`.
  - Also: carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-09

  ## Feedback's naming, wrap, and plugin docs drift

  - Where: `carat/adapters/frame_presenter.rb` line 507 (a group id in a local named `text`), `carat/adapters/status_bar.rb` line 16 (a class comment past the wrap width), `docs/plugins.md` line 69 (the `set_segment` row omits the progress segment at 35 and its place before `lsp`), at 31919d9. Periodic quality. Queue item `messages-tidy`.
  - Why it matters: a misleading name, style drift, and a plugin author misreading where a segment lands.
  - Fix outline: rename the local, rewrap the paragraph, and add the progress to the row's priorities.
  - Also: carat/adapters/status_bar.rb, docs/plugins.md
  - Category: editor
  - Added: 2026-11-09

  ## FramePresenter keeps two dead width wrappers

  - Where: `display_col` and `display_width` in `carat/adapters/frame_presenter.rb` line 299, called only by `test/adapters_frame_presenter.rb` line 317, at 5e4c140. Periodic quality. Queue item 38 (dead public methods).
  - Why it matters: public surface the paint path never uses.
  - Fix outline: delete both and have the test call `DisplayWidth.column(line, line.length, 4)`.
  - Also: test/adapters_frame_presenter.rb
  - Category: editor
  - Added: 2026-11-09

  ## The visual cursor cell ignores documentation styles

  - Where: the visual-mode cursor cell in `FramePresenter` (`token_group` over `buffer.syntax_cache.lookup`, `carat/adapters/frame_presenter.rb` near line 692), which reads only the syntax cache, at the `quick-docs-styles` change.
  - Why it matters: in the pinned `[docs]` split, the cell under the cursor in visual mode takes the plain text's group instead of its markup group, unlike the cells around it.
  - Fix outline: fall back to `buffer.style_at(row, line)` when the cache is inactive and the buffer is styled, as `paint_window` does, with a row in `test/adapters_hover.rb`.
  - Also: test/adapters_hover.rb
  - Category: editor
  - Added: 2026-11-09

  ## A styled float row reads its line and decoded tokens twice

  - Where: `carat/adapters/frame_presenter.rb` line 639, `paint_float_row`, which calls `buffer.line(row)` and `@cache.fetch` once for `paint_text` and again for `paint_tokens` on a styled row. Quality advisory of `float-frame`.
  - Why it matters: duplicated work per row in the presenter's hot path, which the `float-frame` proposal set out to tidy.
  - Fix outline: fetch the line and its decoded form once into locals before the branch and reuse them for the tokens; confirm with `make bench`. Queue item `float-placement`.
  - Category: editor
  - Added: 2026-11-10

  ## Float borders keep their colors under NO_COLOR

  - Where: `carat/adapters/frame_presenter.rb:691` (`paint_border_row`, `paint_title` at 705) against the notification boxes at 504 and 508. Periodic quality at bd86828.
  - Why it matters: the floating-windows spec says the two boxes share a border, yet under NO_COLOR they differ.
  - Fix outline: one rule for both, or the reason recorded, with an `editor_floats` NO_COLOR row. Queue item `float-placement`.
  - Category: editor
  - Added: 2026-11-11

  ## The frame presenter's class comment wraps unevenly (float-placement, quality advisory)

  - Where: `carat/adapters/frame_presenter.rb:90`.
  - Why it matters: style: the class comment line ending "in FloatTitle. The notifications follow at the top right in the same" runs past the file's wrap width while the next lines break short.
  - Fix outline: rewrap the paragraph.
  - Category: editor
  - Added: 2026-11-14

  ### Quality: the slot header's shown view shares the accent without a word in the docs, carat/adapters/frame_presenter.rb:916

  - Why: undocumented side effect; the slot header row's shown view also uses `TabLineSel` and so becomes the bold blue block, but the proposal, design, and README list only the tabs, the tab-page numbers, and the winbar as sharing the accent.
  - Fix: name the slot header in the design and README, or confirm it is intended.
  - Category: editor
  - Added: 2026-11-14

  ### FramePresenter#call is 116 lines

  - Location: carat/adapters/frame_presenter.rb:200 (sprint-4 sweep, quality).
  - Why: one method sizes, keys floats, draws chrome, the start screen, dirty marks, and places the cursor.
  - Fix: move the float-key block (226-239) and the chrome dirtiness loop (289-298) into private methods.
  - Category: editor
  - Added: 2026-11-14

  ## Quality: the ascii icon set is tested three times in carat/adapters/frame_presenter.rb:266

  - Location: carat/adapters/frame_presenter.rb:266, beside :217 and :859 (found reviewing carat-glyphs).
  - Why: options.icons == "ascii" is evaluated at :217 for the border, again at :266 for the separators and winbars, and once per window at :859 in paint_window, so the one decision is duplicated and repeated per window.
  - Fix: compute ascii once at the top of call, reuse it for the border, and pick both separator glyphs there (or keep the row glyph in the one place call already chooses the column glyph).
  - Category: editor
  - Added: 2026-11-15

  ### The frame presenter still paints floats, menus, and messages itself (architecture-review M2)

  Location: `carat/adapters/frame_presenter.rb` (1,274 lines); `TabBar`, `StatusBar`, `Winbar`, `IndentGuides`, and `PaintedRows` were split out already. Why: floats, the completion menu, the message area, notifications, and the diagnostic line are painted inline, so each new overlay grows the file. Fix outline: move float and menu painting and the message rows into painters on the pattern of `StatusBar`, the presenter keeping the frame swap and the window rows.
  - Category: editor
  - Added: 2026-11-15

  ### Insert mode is shown twice, in the pill and on the message row

  - Location: `carat/adapters/frame_presenter.rb:1255`.
  - Why: the status bar's `INSERT` pill and `-- INSERT --` on the message row say the same thing and take the message row while typing (ux-pass review finding 6). Reproduction: start on a file, `i`, `openspec/changes/archive/*-ux-pass/screens/time-insert-char.txt`, rows 23 and 24.
  - Fix: drop the message-row mode text while the status bar shows the mode pill, or add a `showmode` option defaulting to off.
  - Category: editor
  - Added: 2026-11-15

  ### The completion popup is the only float without a border

  - Location: `carat/adapters/frame_presenter.rb:661` (borders only for an edged float), the completion float.
  - Why: hover, the finder, the palette, and the key-hint menu share a rounded `#6c7286` border with a bold title; the completion popup has neither, and no rule says when a float is borderless (ux-pass review finding 8). Reproduction: start on a Ruby file with a language server, `8G`, `o`, `gre`, `openspec/changes/archive/*-ux-pass/screens/float-completion-lsp.txt` against `float-hover.txt`.
  - Fix: decide the rule (every float bordered, or inline lists near the cursor borderless), record it in `docs/architecture.md` with the float style, and make the completion popup follow it.
  - Also: docs/architecture.md
  - Category: editor
  - Added: 2026-11-15

  ### FramePresenter compares the float key twice in a row
  - Location: carat/adapters/frame_presenter.rb:236
  - Why: same_ints?(@float_key, back.floats) runs twice. Folded into ui-code-tidy.
  - Fix: compute it once into a local.
  - Category: editor
  - Added: 2026-11-17

  ### A notice box covers the whole row on narrow screens
  - Location: carat/adapters/frame_presenter.rb:460
  - Why: the comment says half the screen, but NOTICE_MIN_WIDTH overrides it below 40 columns and from 8 to 21 columns the box clamps to left 0 across the row. Folded into ui-code-tidy.
  - Fix: cap the width at cols - 2, or correct the comment and the map.
  - Category: editor
  - Added: 2026-11-17

  ### The Visual cursor cell loses a documentation buffer's markup

  - Location: carat/adapters/frame_presenter.rb:742, :826 (sweep, quality).
  - Why: place_cursor reads the group from syntax_cache.lookup while paint_window paints a styled buffer from style_at, so the cursor cell shows Normal.
  - Fix outline: one private helper choosing the entry as paint_window does.
  - Category: editor
  - Added: 2026-11-17

  ### FramePresenter exposes test-only wrappers

  - Location: carat/adapters/frame_presenter.rb:318, :1235, docs/codebase-map.md:462 (sweep, quality).
  - Why: public display_col and display_width wrap DisplayWidth.column for one test; diagnostic_group is a public class method under private.
  - Fix outline: test DisplayWidth.column directly, make them private, update the map entry.
  - Also: docs/codebase-map.md
  - Category: editor
  - Added: 2026-11-17

  ### Replace mode shows no mode message

  - Location: carat/adapters/frame_presenter.rb:1256 (sweep, quality, Neovim compatibility).
  - Why: paint_message shows -- INSERT -- and the visual modes but nothing in Replace, where Neovim prints -- REPLACE --.
  - Fix outline: add the branch with a frame presenter test and a docs/compatibility.md note.
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-17

  ### Class comments in the UI adapters are ragged

  - Location: carat/adapters/frame_presenter.rb:43, :90, status_bar.rb:16, set_command_handler.rb:17, highlight.rb:6, frame.rb:15, :31 (sweep, quality).
  - Why: later edits left them past or short of the 72-column wrap.
  - Fix outline: rewrap them.
  - Category: editor
  - Added: 2026-11-17

  ### Replace mode shows no mode message (sprint-16 sweep quality)

  - Location: carat/adapters/frame_presenter.rb:1260 (paint_message).
  - Why: Neovim's showmode prints -- REPLACE -- in replace mode; carat prints nothing, a compatibility gap.
  - Fix outline: add the REPLACE branch and a row in test/adapters_frame_presenter.rb and docs/compatibility.md. Pool item `frame-presenter-tidy`.
  - Also: test/adapters_frame_presenter.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-18

  ### FramePresenter's public surface is wider than its callers (sprint-16 sweep quality)

  - Location: carat/adapters/frame_presenter.rb:320 (display_col, display_width), :1252 (self.diagnostic_group).
  - Why: public wrappers used only by place_cursor, paint_diagnostic, and one test widen the class's surface.
  - Fix outline: make them private, the test calling DisplayWidth.column directly. Pool item `frame-presenter-tidy`.
  - Category: editor
  - Added: 2026-11-18

  ### The bracket pair key multiplies by a bare number (sprint-19 review quality)

  - Location: `carat/adapters/frame_presenter.rb:1246`
  - Why: pair_key multiplies by 1_000_003 and the column bound it assumes is written only in the archived design.md, so a reader cannot see why it is safe.
  - Fix: a private constant (PAIR_KEY_STRIDE) with a comment that columns stay below it. Queued in `render-tidy`.
  - Category: editor
  - Added: 2026-11-19

  ### frame_presenter class comment leaves a short line
  - Location: carat/adapters/frame_presenter.rb:57
  - Why: the rewrapped class comment leaves a line ending in 'column. With' before 'indentguides' on the next line, which reads badly
  - Fix: reflow lines 57 to 59 so the sentence 'With indentguides ...' continues the paragraph
  - Category: editor
  - Added: 2026-11-19

  ### Find_pair bounds the search by window.top + window.height buffer lines, (sprint-20 sweep quality, frame_presenter.rb:1203)

  - Location: `carat/adapters/frame_presenter.rb:1203`
  - Why: find_pair bounds the search by window.top + window.height buffer lines, which under a closed fold is not the range the window shows: a partner drawn below a fold is never matched and hidden folded rows are scanned
  - Fix: bound it by the last buffer row the window shows (the fold-aware bottom ArrangeView computes) and add a MatchParen row with a fold to test/adapters_frame_presenter.rb
  - Also: test/adapters_frame_presenter.rb
  - Category: editor
  - Added: 2026-11-19

  ### The message row still shows the visual mode indicators the pill already shows
  - Location: carat/adapters/frame_presenter.rb, `paint_message`, the VISUAL, VISUAL_LINE, and VISUAL_BLOCK branches; openspec/specs/visual-mode/spec.md, the requirement of the message row's visual indicator
  - Why: the brief drops `-- INSERT --` because the status bar's pill shows the mode; `-- VISUAL --`, `-- VISUAL LINE --`, and `-- VISUAL BLOCK --` repeat the pill the same way and stay unstyled in `Normal`, so the row is inconsistent between insert and visual mode.
  - Fix: drop the three branches, change the visual-mode and screen-rendering requirements and the tests of editor_visual and adapters_frame_presenter (the keys of a pending count stay at the right edge), or paint them in `ModeMsg` if they are kept.
  - Also: openspec/specs/visual-mode/spec.md
  - Category: editor
  - Added: 2026-11-20

  ### carat/adapters/frame_presenter.rb:1203: find_pair bounds the MatchParen search by window.top + window.height (sprint-22 sweep quality)

  - Location: `carat/adapters/frame_presenter.rb:1203`
  - Why: find_pair bounds the MatchParen search by window.top + window.height, not window.shown_end as HighlightView does (highlight_view.rb:69), so with a closed fold a partner shown below the fold is not matched and one hidden inside the fold is
  - Fix: bound by window.shown_end and pass over rows inside closed folds
  - Category: editor
  - Added: 2026-11-20

  ### A token span on a float's selected row leaves a NormalFloat hole in the PmenuSel bar
  - Location: carat/adapters/frame_presenter.rb:682 (paint_tokens on the float layer), carat/domain/themes.rb:657
  - Why: a syntax or file-icon span on a plugin float's selected row is painted as its group on the float layer, whose background is NormalFloat's when the group has none of its own, so an icon or Comment span breaks the PmenuSel bar and loses PmenuSel's REVERSE in 16 colors; the picker's icons on its selected row will show it. Not fixed in picker-styles-b: it changes painting, new behavior beyond a fix round.
  - Fix: on a menu's selected row give a token group without its own background the row's PmenuSel background (a selected-row layer or a background override in paint_tokens), with a test reading a Comment span's background on the selected row.
  - Merged: ### A token span on a float's selected row breaks the PmenuSel bar (still present at the package head)
  - Location: carat/adapters/frame_presenter.rb:682 (paint of a float's syntax and file-icon spans), carat/domain/themes.rb:657 (a float group without its own background takes NormalFloat's)
  - Why: a syntax or file-icon span on a float's selected row is painted as its group on the float layer, so an icon or Comment span leaves a NormalFloat hole in the PmenuSel bar and loses PmenuSel's REVERSE in 16 colors; the spec's drawn-as-tokens wording allows it, but the picker's icons on its selected row will show it; raised by the quality review twice in this run (the fix round's entry above and again at the head), merged here as one finding
  - Fix: on a menu's selected row give a token group without its own background the row's PmenuSel background (a selected-row layer or a background override in paint_tokens), with a test reading a Comment span's background on the selected row
  - Also: carat/domain/themes.rb
  - Category: editor
  - Added: 2026-11-20

  ### The frame presenter's guide local packs the marks bit (sprint-24 review quality)

  - Location: `carat/adapters/frame_presenter.rb:872`, `:900`, `:907`, `:917`
  - Why: the local named guide now holds `(key * 2) + mark`, the repaint input passed to PaintedRows, so its name misleads.
  - Fix: rename it to `repaint_key` wherever it is passed.
  - Category: editor
  - Added: 2026-11-21

  ### 1469 lines and 60 methods paint windows, headers, winbars at carat/adapters/frame_presenter.rb:1 (sprint-26 sweep quality, note 35)

  - Location: carat/adapters/frame_presenter.rb:1
  - Why: 1469 lines and 60 methods paint windows, headers, winbars, separators, floats and their borders, notifications, the message row, diagnostics, and the bracket pair in one class
  - Fix: extract float and notification painting into collaborators as StatusBar, Winbar, and TabBar were, keeping the hot window path explicit
  - Category: editor
  - Added: 2026-11-22

  ### float_key is read before build_key fills it at carat/adapters/frame_presenter.rb:246 (sprint-27 review quality, note 6)

  - Location: carat/adapters/frame_presenter.rb:246
  - Why: float_key = @float_painter.key is taken before @float_painter.build_key refills it; it works only because FloatPainter#key is one array cleared and refilled in place, and it reads like a stale copy.
  - Fix: read the key after build_key, or say in a comment that it is the painter's live array.
  - Category: editor
  - Added: 2026-11-22

  ### The bottom panel is not on the darker surface
  - Location: `carat/adapters/frame_presenter.rb`, `paint_window` (the sidebar layer is chosen by `window.fixed_width`, which the bottom panel's window does not set)
  - Why: `docs/design.md` section 1 lists the panels (row 0, sidebars, the bottom panel) as one surface level behind the status bar; the panel still draws on `Normal` with a separator row above it, so only the sidebars follow the Edges-by-background rule.
  - Fix: give the panel window the sidebar layer (a `Window#fixed_height` test beside `fixed_width`), draw no row of `─` where the panel meets the editor unless `plain` or `basic_colors`, and extend the two screen-rendering scenarios.
  none
  - Also: docs/design.md
  - Category: editor
  - Added: 2026-11-22

  ### Two comments overflow the wrap width at carat/adapters/frame_presenter.rb:45 (sprint-29 review quality)

  - Location: carat/adapters/frame_presenter.rb:45 (91 columns), carat/adapters/float_painter.rb:263 (82 columns)
  - Why: window-surfaces' comment edits left lines past the files' 72 to 75 column wrap, as the entry "Four comments of bars break their file's wrap width" records for other files.
  - Fix: rewrap both paragraphs.
  - Also: carat/adapters/float_painter.rb
  - Category: editor
  - Added: 2026-11-22

  ### Match highlighting still walks the matches left of the horizontal scroll
  - Location: carat/adapters/frame_presenter.rb, paint_matches (the walk starts at code point 0 of the row).
  - Why: each match left of the scroll is an engine call charged to the frame's budget, so a long line scrolled far right spends the budget on matches nobody sees. Starting the walk at the scroll column instead changes which matches are found when matches overlap (the pattern aa on aaa), so the highlight would differ from Neovim's, which walks from the line start; the delivery fixed only the stale stamp of rows painted after the stop.
  - Fix: keep the walk from 0 but skip the engine call chain left of the scroll when the pattern cannot match twice at overlapping offsets (a literal with no repeated prefix), or cache the match starts per decoded line in LineCache and read them per frame.
  - Category: editor
  - Added: 2026-11-23

  ### paint_row takes 17 positional parameters (paint_window at 571 takes at carat/adapters/frame_presenter.rb:817 (sprint-30 sweep quality, note 41)

  - Location: carat/adapters/frame_presenter.rb:817
  - Why: paint_row takes 17 positional parameters (paint_window at 571 takes 10), grown by #318 when three instance variables became arguments, so a call site is read by counting
  - Fix: group the per-row inputs (row, current, number_hl, number, sign, sign_group) in a small reused record or keep them as presenter state set once per window
  - Category: editor
  - Added: 2026-11-23

  ### FramePresenter repeats Slot#headed?'s left-sidebar rule at carat/adapters/frame_presenter.rb:765 (sprint-31 review quality)
  - Location: carat/adapters/frame_presenter.rb:765, carat/domain/slot.rb:78
  - Why: paint_header tests `slot.side == :left && slot.views.length < 2` itself while ArrangeView reserves the row by Slot#headed?, so the rule lives in two places and a change to one (the right sidebar's head, surface-edges-fix's finding) leaves a header row painted that was never reserved, or the reverse.
  - Fix: one Slot predicate for "headed by the project" that both read, with the slot test holding its cases.
  - Also: carat/domain/slot.rb
  - Category: editor
  - Added: 2026-11-23

  ### FramePresenter reads the branch through the status bar at carat/adapters/frame_presenter.rb:715 (sprint-31 review quality)
  - Location: carat/adapters/frame_presenter.rb:715 and :766 (`@status_bar.slots.branch`)
  - Why: the tab row's head takes the branch from another adapter's internals, so the head depends on StatusBar keeping its slots public and on the status bar being built first.
  - Fix: give the presenter the StatusSlots it shares, or pass the branch in, so neither bar reaches into the other.
  - Category: editor
  - Added: 2026-11-23

  ### public display_col and display_width wrap Domain::DisplayWidth, used only at line at carat/adapters/frame_presenter.rb:334 (sprint-32 sweep quality, note 41)
  - Location: carat/adapters/frame_presenter.rb:334
  - Why: public display_col and display_width wrap Domain::DisplayWidth, used only at line 517 and by test/adapters_frame_presenter.rb:599
  - Fix: make them private (or inline) and have the test call Domain::DisplayWidth.column
  - Category: quality

  ### The marked-row test repeats the mark test beside it at carat/adapters/frame_presenter.rb:642 (sprint-32 review quality)
  - Location: carat/adapters/frame_presenter.rb:639 (@mark_here) and :642 (here)
  - Why: both test row < count && fold < 0 on adjacent lines, so a change to which rows draw marks can leave the marked row's rule behind.
  - Fix: one local for a shown, unfolded row both read.
  - Category: quality

  ## Small surface and wording tidy of the sweep (sprint-14 sweep quality)

  - Where: `display_col` in `carat/adapters/frame_presenter.rb` line 359, public with one internal caller, `display_width` at line 365; one part of the sprint-14 sweep's quality entry, whose other parts are in the backlogs of the process runner, the window requests, and the file requests.
  - Why it matters: needless public surface: nothing outside the presenter calls `display_col`, so its public place reads as an interface the presenter does not offer.
  - Fix outline: move `display_col` below `private`, or call `Domain::DisplayWidth.column` from `display_width` and drop the wrapper. Queued in `ui-code-tidy`.
  - Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open, `display_col` is public (above the `private` of line 401) and `display_width` is its only caller; the entry moved here from the keymap backlog, where only its `apply` part (made private by the keymap sweep) was the keymap's.
  - Category: editor
  - Added: 2026-11-17

  From docs/queue-feature.md, Pool item 1, the whole line (it leaves the queue; its :765 and :715 headings are this task's; surface-edges-fix's headings: the :cd project name and the narrow cut in task 6, the right sidebar in docs/sprints/sprint.20261204T221835Z.md; tab_bar.rb:132 in task 6):

  1. `sidebar-head-tidy` (T6, estimated medium, Presenters): surface-edges-fix's 4 headings; `frame_presenter.rb:765` repeats `slot.rb:78`, `:715` reads the branch through the status bar.

  From docs/queue-feature.md, Pool item 5, its `panel-surface` part ("### The bottom panel is not on the darker surface", this task's; the line whole is in task 1's Entry)

  From docs/queue-backlog.md, Pool item 8, its `domain-tidy` sweep note 41 (display_col and display_width, this task's; the line whole is in task 10's Entry)

## Task 6: The tab bar's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 10 entries: docs/backlog/carat/adapters/tab_bar.rb.md (10); docs/queue-feature.md Pool item 2, `tab-bar-tidy` (it leaves the queue, whole in this task's Entry), and docs/queue-backlog.md Pool item 4's `comment-wrap-tidy` (its last part, sweep 39, here; it leaves the queue with `messages-tidy-b`, the line whole in this task's Entry)
- Heading: ### Quality: the tab bar's modified-mark fallback cannot trigger, carat/adapters/tab_bar.rb:137; ### carat/adapters/tab_bar.rb:22: NO_NAME "[No Name]" is also defined in carat/adapters/winbar.rb:18, carat/adapters/status_bar.rb:47 (sprint-22 sweep quality); ### Comment lines left unwrapped in three files (sprint-24 sweep quality); ### The project name is the base directory of the last opened file; ### A narrow sidebar cuts the head silently; ### The tab mark under a focused float; ### TabBar#paint_head re-derives the last path segment at carat/adapters/tab_bar.rb:132 (sprint-31 review quality); ### The tab bar re-scans the list for a shared name on every width; ### and carat/adapters/tab_bar.rb:14 comment lines left unwrapped by the last edits at carat/plugin_api.rb:422 (sprint-32 sweep quality, note 39); ### shares_name? scans every buffer and runs from tab_width inside span_width's at carat/adapters/tab_bar.rb:213 (sprint-32 sweep quality, note 46)
- Where: carat/adapters/tab_bar.rb:1 to :390 (390 lines at f2b7a94), its entries citing :14, :19, :22, :132, :137, :213 as of their writing; the chrome sprint (#381) rewrote the tab row, so its cited lines moved
- Accepted when: each of the 10 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_tab_bar row (make test-one T=test/adapters_tab_bar.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (10):
  From docs/backlog/carat/adapters/tab_bar.rb.md (10):

  ### Quality: the tab bar's modified-mark fallback cannot trigger, carat/adapters/tab_bar.rb:137

  - Why: speculative generality; the `mark(set)` fallback to the ASCII mark cannot trigger, since every shipped set's modified glyph is one cell and the sets are constants, yet it measures the glyph for each modified tab on every frame.
  - Fix: drop the fallback and add a test that each set's modified glyph measures one cell, or test the fallback through a wide glyph.
  - Category: editor
  - Added: 2026-11-14

  ### carat/adapters/tab_bar.rb:22: NO_NAME "[No Name]" is also defined in carat/adapters/winbar.rb:18, carat/adapters/status_bar.rb:47 (sprint-22 sweep quality)

  - Location: `carat/adapters/tab_bar.rb:22`
  - Why: NO_NAME "[No Name]" is also defined in carat/adapters/winbar.rb:18, carat/adapters/status_bar.rb:47, carat/use_cases/buffers/list_buffers.rb:22, and written out in carat/domain/messages.rb:22
  - Fix: one Domain::Messages::NO_NAME constant that the other four use
  - Also: carat/adapters/winbar.rb, carat/adapters/status_bar.rb, carat/use_cases/buffers/list_buffers.rb, carat/domain/messages.rb
  - Category: editor
  - Added: 2026-11-20

  ### Comment lines left unwrapped in three files (sprint-24 sweep quality)

  - Location: `carat/adapters/tab_bar.rb:19`, `carat/use_cases/plugins/plugin_router.rb:60`, `carat/use_cases/plugins/file_requests.rb:28`
  - Why: unwrapped lines amid wrapped prose.
  - Fix: rewrap to the surrounding width.
  - Also: carat/use_cases/plugins/plugin_router.rb, carat/use_cases/plugins/file_requests.rb
  - Category: editor
  - Added: 2026-11-21

  ### The project name is the base directory of the last opened file
  - Location: `carat/adapters/tab_bar.rb`, `paint_head` (reads `BufferList#base`)
  - Why: `base` is set at startup and by `OpenFile`, not by `:cd`, so after a directory change the head can name the old project until a file is opened; the explorer's root row follows the working directory.
  - Fix: have the working-directory change set `BufferList#base`, or give the presenter the working directory through the state, with a test that `:cd` renames the head.
  - Category: editor
  - Added: 2026-11-23

  ### A narrow sidebar cuts the head silently
  - Location: `carat/adapters/tab_bar.rb`, `paint_head`
  - Why: below about 14 columns the project is cut at the sidebar's edge with no ellipsis, and the branch is dropped first; the council defers the rules for narrow widths.
  - Fix: in the narrow-widths item, cut the project with an ellipsis and drop the branch below a width, with a table-driven test of the widths.
  - Category: editor
  - Added: 2026-11-23

  ### The tab mark under a focused float
  - Location: `carat/adapters/tab_bar.rb`, `selected_buffer`
  - Why: a focused float, such as the finder, is `state.window`, so its scratch buffer leaves no tab selected, as the explorer's did before this change; the brief asks for sidebars only.
  - Fix: while a float has focus, select the tab of the layout window (`TabPage#layout_window`) in `selected_buffer`, with a test that focuses a float over a file window.
  - Category: editor
  - Added: 2026-11-23

  ### TabBar#paint_head re-derives the last path segment at carat/adapters/tab_bar.rb:132 (sprint-31 review quality)
  - Location: carat/adapters/tab_bar.rb:132, beside carat/domain/buffer.rb:276 (name_start) and PluginApi::Paths.basename
  - Why: a third copy of the slash scan, each with its own edge cases (the root, a trailing slash), so they can disagree on what the project is called.
  - Fix: one shared index helper in the domain that the head, Buffer#name_start, and the tabs read.
  - Also: carat/domain/buffer.rb
  - Category: editor
  - Added: 2026-11-23

  ### The tab bar re-scans the list for a shared name on every width
  - Location: `carat/adapters/tab_bar.rb`, `shares_name?` called by `tab_width` and `paint_tab`.
  - Why: each tab width compares its name with every other file tab, and the overflow loops call `span_width` repeatedly, so a row with many listed files costs about the cube of the tab count in byte compares per frame (most end on the length test); no allocation, but it grows with the buffer list.
  - Fix: compute once per paint a count of tabs per last segment, or cache a shared flag on `BufferList` flushed on open, close, and rename, and read it in `tab_width`.
  - Category: editor
  - Added: 2026-11-24

  ### and carat/adapters/tab_bar.rb:14 comment lines left unwrapped by the last edits at carat/plugin_api.rb:422 (sprint-32 sweep quality, note 39)
  - Location: carat/plugin_api.rb:422
  - Why: and carat/adapters/tab_bar.rb:14 comment lines left unwrapped by the last edits amid 72-column text
  - Fix: rewrap them
  - Merged: sprint-32 sweep note 64, the same finding
  - Category: quality

  ### shares_name? scans every buffer and runs from tab_width inside span_width's at carat/adapters/tab_bar.rb:213 (sprint-32 sweep quality, note 46)
  - Location: carat/adapters/tab_bar.rb:213
  - Why: shares_name? scans every buffer and runs from tab_width inside span_width's loops and again from paint_tab, so an overflowing row costs quadratic to cubic byte compares per frame
  - Fix: compute the shared-name flags once per paint
  - Category: quality

  From docs/queue-feature.md, Pool item 2, the whole line (it leaves the queue; the focused float heading and sweep note 46 are this task's; the stale first-tab spec scenarios are in docs/sprints/sprint.20261204T221836Z.md task 7):

  2. `tab-bar-tidy` (T6, estimated small): "### The tab mark under a focused float"; tab-name-parent's re-scan per width (`tab_bar.rb:213`, sweep note 46) and stale first-tab spec scenarios.

  From docs/queue-backlog.md, Pool item 4, its `comment-wrap-tidy` part (sweep 39, tab_bar.rb:14 and plugin_api.rb:422, this task's, its last part; its batch 3 parts are in docs/sprints/sprint.20261204T215002Z.md and docs/sprints/sprint.20261204T221835Z.md), the line whole as it stood:

  4. `comment-wrap-tidy`, `messages-tidy-b` (T6, estimated small each): batch 3's rest (its EditorState comment and end_visual parts planned into docs/sprints/sprint.20261204T215002Z.md), sweep 39; sweep 40, the history rule in two callers (sweep 77 planned into docs/sprints/sprint.20261204T215000Z.md; sweep 5, 6, 58, 62 into docs/sprints/sprint.20261204T221835Z.md).

## Task 7: The status bar's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 10 entries: docs/backlog/carat/adapters/status_bar.rb.md (10)
- Heading: ## Bar and frame findings of the periodic review at 186ddfb; ## Quality: the icon set name "ascii" is a string literal in four places, carat/adapters/status_bar.rb:254; ### StatusBar requires plugin_api without using it; ### Three bars define [No Name]; ### The No Name label is spelled in five files (sprint-16 sweep quality); ### Comments break their wrap width at carat/adapters/status_bar.rb:17 (sprint-28 review quality note 5, sweep notes 39, 58); ### Server states differ only by the dot's color; ### The folder cannot be dropped on a narrow bar; ### The lsp group is computed twice per paint; ### The server state dot is the modified icon at carat/adapters/status_bar.rb:346 (sprint-30 review quality)
- Where: carat/adapters/status_bar.rb:1 to :722 (722 lines at f2b7a94), its entries citing :1, :8, :17, :47, :254, :346 as of their writing; the chrome sprint (#381) rewrote the status bar, so its cited lines moved; the motion sprint's task 5 turns the spinner dim after this sweep
- Accepted when: each of the 10 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_status_bar or adapters_status_fields row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (10):
  From docs/backlog/carat/adapters/status_bar.rb.md (10):

  ## Bar and frame findings of the periodic review at 186ddfb

  - Where: `carat/adapters/status_bar.rb` line 1 requires `../plugin_api` and names none of it; `carat/adapters/frame_presenter.rb` line 299 `display_col` and `display_width` are public but used only inside; `NO_NAME` is defined in `status_bar.rb` line 47, `tab_bar.rb` line 23, and `winbar.rb` line 214. Periodic quality at 186ddfb, queued in `bars-tidy`, the `NO_NAME` triplicate in `top-rows` (the notice border folded into `float-frame`, which drew both boxes through one painter).
  - Why it matters: a dead require, a wide public surface, and three constants to keep in step.
  - Fix outline: drop the require; move `display_width` below `private` and drop `display_col` (update the area 13 entry); one `[No Name]` on `Domain::Buffer`.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-10

  ## Quality: the icon set name "ascii" is a string literal in four places, carat/adapters/status_bar.rb:254

  - Location: carat/adapters/status_bar.rb:254, carat/adapters/frame_presenter.rb:217, :266, and :859, beside carat/adapters/options.rb:156 (found reviewing carat-glyphs).
  - Why: the set name is compared as a string literal at each site, so a rename or a new set has to find them all.
  - Fix: add an Options#ascii_icons? predicate (or an Icons::ASCII_SET constant) and use it at each site so the set name lives in one place.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-15

  ### StatusBar requires plugin_api without using it
  - Location: carat/adapters/status_bar.rb:1
  - Why: the only adapter requiring it, naming no PluginApi constant. Folded into ui-code-tidy.
  - Fix: remove the require.
  - Category: editor
  - Added: 2026-11-17

  ### Three bars define [No Name]

  - Location: carat/adapters/status_bar.rb:47, tab_bar.rb:22, winbar.rb:18 (sweep, quality).
  - Why: three copies of one constant.
  - Fix outline: one domain constant the three read.
  - Category: editor
  - Added: 2026-11-17

  ### The No Name label is spelled in five files (sprint-16 sweep quality)

  - Location: carat/adapters/status_bar.rb:47, tab_bar.rb:22, winbar.rb:18, carat/use_cases/buffers/list_buffers.rb:22, carat/domain/messages.rb:22.
  - Why: architecture section 5 puts a constant several files need in the domain.
  - Fix outline: one Domain::Messages::NO_NAME read by all five.
  - Also: carat/use_cases/buffers/list_buffers.rb, carat/domain/messages.rb
  - Category: editor
  - Added: 2026-11-18

  ### Comments break their wrap width at carat/adapters/status_bar.rb:17 (sprint-28 review quality note 5, sweep notes 39, 58)

  - Location: carat/adapters/status_bar.rb:8, :17, :25; .github/workflows/ci.yml:26, :161; .claude/workflows/deliver-change.js:124, :130; tools/gates.sh:517
  - Why: overlong and one-word comment lines left by ui-groups and earlier edits.
  - Fix: rewrap.
  - Also: .github/workflows/ci.yml, .claude/workflows/deliver-change.js, tools/gates.sh
  - Category: editor
  - Added: 2026-11-22

  ### Server states differ only by the dot's color
  - Location: `carat/adapters/status_bar.rb` (`paint_lsp`, `lsp_group`)
  - Why: starting, indexing, ready, and stopped are the same dot, so at 16 colors and under NO_COLOR, where the group colors collapse, they read alike; the crash and untrusted hints still name themselves.
  - Fix: in the terminal-byte proof of NO_COLOR and 16 colors (`ui-groups-c`), decide whether the dot needs a second glyph for stopped.
  - Category: editor
  - Added: 2026-11-23

  ### The folder cannot be dropped on a narrow bar
  - Location: `carat/adapters/status_bar.rb` (`paint_file_name`, `fit`)
  - Why: the folder is part of the file entry, which is never dropped, so a long path takes the width a narrow bar's other segments need before the file is cut.
  - Fix: draw only the last segment of the path when the bar is narrow, or give the folder its own entry of low priority.
  - Category: editor
  - Added: 2026-11-23

  ### The lsp group is computed twice per paint
  - Location: `carat/adapters/status_bar.rb` (`paint_entry`, `paint_lsp`)
  - Why: `paint_lsp` and the closing space in `paint_entry` each call `lsp_group`, a small duplication kept because returning the column and the group together would allocate each frame.
  - Fix: keep the group in an integer instance variable that `paint_lsp` sets and `paint_entry` reads.
  - Category: editor
  - Added: 2026-11-23

  ### The server state dot is the modified icon at carat/adapters/status_bar.rb:346 (sprint-30 review quality)

  - Location: carat/adapters/status_bar.rb:346 (paint_lsp), :360 (lsp_width), beside :255 (the modified file mark)
  - Why: since #321 the bar draws the language server state with Icons.glyph("modified"), whose ASCII form is `*`, the same glyph the bar puts after a modified file name, so under the ascii icon set `ruby-lsp *` reads as a modified marker; the icon is named for another meaning.
  - Fix: add a named icon for the state dot to Domain::Icons with its nerd, unicode, and ascii forms and use it in paint_lsp and lsp_width; accepted when an ascii status bar snapshot shows the state glyph apart from the modified mark.
  - Category: editor
  - Added: 2026-11-23
  - Merged: ### The server state dot borrows the modified icon at carat/adapters/status_bar.rb:346 (sprint-31 review quality)
  - Location: carat/adapters/status_bar.rb:346 and :360 (`Icons.glyph("modified", set)` in paint_lsp and lsp_width)
  - Why: the lsp slot draws its state dot with the glyph named for the buffer's modified mark, so a change to the modified icon restyles the server state too, and the name hides what the dot means.
  - Fix: an icon name of its own for the state dot in Icons, with the status bar test reading it.

## Task 8: The small rendering adapters' backlog is triaged and its live entries fixed

- Source: 5 backlog files, 8 entries: docs/backlog/carat/adapters/indent_guides.rb.md (1); docs/backlog/carat/adapters/painted_rows.rb.md (1); docs/backlog/carat/adapters/screen_presenter.rb.md (3); docs/backlog/carat/adapters/sgr_table.rb.md (2); docs/backlog/carat/adapters/whitespace_marks.rb.md (1); docs/queue-feature.md Pool item 3, `terminal-colors` (its NO_COLOR heading here, its 16-colour heading in task 11, TERM=xterm in docs/sprints/sprint.20261204T221835Z.md; it leaves the queue, whole in this task's Entry)
- Heading: ## IndentGuides keeps a magic stamp shift, a doubled guard, and a misleading helper name; ### carat/adapters/painted_rows.rb:112: syntax_at is public but only same? in the same (sprint-22 sweep quality); ### the constructor derives its palette name from theme.name and at carat/adapters/screen_presenter.rb:64 (sprint-26 sweep quality, note 37); ### the constructor rebuilds the background word from theme.paints_background? and at carat/adapters/screen_presenter.rb:65 (sprint-26 sweep quality, note 52); ### NO_COLOR keeps every theme color in the bytes the terminal receives; ## Comments name only the cursor-line layer; ### carat/adapters/sgr_table.rb:70: the helpers basic, color (81), level (113), and distance (sprint-22 sweep quality); ### Trailing whitespace marks stop at a tab (sprint-24 review and sweep quality)
- Where: carat/adapters/indent_guides.rb:1 to :238 (238 lines at f2b7a94), its entries citing :62 as of their writing; carat/adapters/painted_rows.rb:1 to :172 (172 lines at f2b7a94), its entries citing :112 as of their writing; carat/adapters/screen_presenter.rb:1 to :359 (359 lines at f2b7a94), its entries citing :64, :65 as of their writing; carat/adapters/sgr_table.rb:1 to :129 (129 lines at f2b7a94), its entries citing :8, :70 as of their writing; carat/adapters/whitespace_marks.rb:1 to :137 (137 lines at f2b7a94), its entries citing :86 as of their writing
- Accepted when: each of the 8 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_indent_guides, adapters_whitespace_marks, adapters_screen_presenter, or adapters_frame_presenter row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 5 backlog files (8):
  From docs/backlog/carat/adapters/indent_guides.rb.md (1):

  ## IndentGuides keeps a magic stamp shift, a doubled guard, and a misleading helper name

  - Where, at 6cb3c55: `carat/adapters/indent_guides.rb` line 62 (the settings stamp shifts by the unnamed 16_384 and folds in `@tabstop`, which `build_key` already puts in the geometry key), line 106 (`paint` checks `@code == 0` and `i >= @rows` although its only caller, `carat/adapters/frame_presenter.rb` line 785, passes -1 unless the row is guided and inside the buffer), line 132 (private `indent_of(line)` returns a display width while `Buffer#indent_of(row)` returns the whitespace string); `test/adapters_indent_guides.rb` line 150 (the glyph case `default` sets `indentguides = true`, which `state_for` already does). Quality advisories in `indent-guides`.
  - Why it matters: the unnamed shift and the doubled tabstop make the stamp harder to check against `INDENT_CAP` and `SCOPE_SHIFT`; two guards for one condition can drift apart; one method name with two meanings misleads a reader of either file; the dead branch suggests the default case differs from the others.
  - Fix outline: name the shift as a constant beside `INDENT_CAP` and `SCOPE_SHIFT` and drop `@tabstop` from the stamp; keep one guard, either dropping it from `paint` or setting `@guide_row` to the row whenever it is guided; rename the helper `indent_width`; drop the assignment and leave `default` with no branch.
  - Also: carat/adapters/frame_presenter.rb, test/adapters_indent_guides.rb
  - Category: editor
  - Added: 2026-11-10

  From docs/backlog/carat/adapters/painted_rows.rb.md (1):

  ### carat/adapters/painted_rows.rb:112: syntax_at is public but only same? in the same (sprint-22 sweep quality)

  - Location: `carat/adapters/painted_rows.rb:112`
  - Why: syntax_at is public but only same? in the same class calls it
  - Fix: make it private or inline it
  - Category: editor
  - Added: 2026-11-20

  From docs/backlog/carat/adapters/screen_presenter.rb.md (3):

  ### the constructor derives its palette name from theme.name and at carat/adapters/screen_presenter.rb:64 (sprint-26 sweep quality, note 37)

  - Location: carat/adapters/screen_presenter.rb:64
  - Why: the constructor derives its palette name from theme.name and its background word from paints_background? mapped to theme or terminal, while use_theme (:95) compares the option words, agreeing only because Themes::BACKGROUNDS is exactly those two words and find keeps a known name
  - Fix: take theme_name: and background: words in the constructor (EditorAssembly has them) so both paths compare the same values
  - Category: editor
  - Added: 2026-11-22

  ### the constructor rebuilds the background word from theme.paints_background? and at carat/adapters/screen_presenter.rb:65 (sprint-26 sweep quality, note 52)

  - Location: carat/adapters/screen_presenter.rb:65
  - Why: the constructor rebuilds the background word from theme.paints_background? and takes the theme name from the found theme, a second way to set the palette beside use_theme that mirrors Themes.find's "theme" rule
  - Fix: construct with the options' theme and background words (or have the constructor call use_theme) so one method decides the table
  - Category: editor
  - Added: 2026-11-22

  ### NO_COLOR keeps every theme color in the bytes the terminal receives
  - Location: `carat/adapters/screen_presenter.rb`, `carat/adapters/sgr_table.rb` (`sequence`), `carat/drivers/ansi_terminal.rb` (`no_color?`)
  - Why: under NO_COLOR the editor changes glyphs and fills but still writes 256-color or 24-bit sequences (the smoke case in `test/smoke_editor.rb` shows `38;5;` in the bar under NO_COLOR); the no-color convention asks for no color sequences, and `docs/compatibility.md` and the specs say only that the groups are kept, so the smoke case proves the bold-versus-plain difference and not the absence of colors
  - Fix: give `SgrTable.from_theme` a plain mode that writes the attributes and no color, set from `terminal.no_color?` in `EditorAssembly#open`, and change the specs that say NO_COLOR keeps the groups to say it keeps the attributes
  - Also: carat/adapters/sgr_table.rb, carat/drivers/ansi_terminal.rb, test/smoke_editor.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-24

  From docs/backlog/carat/adapters/sgr_table.rb.md (2):

  ## Comments name only the cursor-line layer

  - Where: the `SgrTable` class comment in `carat/adapters/sgr_table.rb` line 8, `Frame`'s comment in `carat/domain/frame.rb` line 13, and `docs/architecture.md` line 260, at the `quick-docs-styles` change. Quality advisory in `quick-docs-styles`.
  - Why it matters: cells and sequences now also carry `Highlight::FLOAT_LAYER`, so the comments mislead a reader adding a layer.
  - Fix outline: mention the float layer in all three.
  - Also: carat/domain/frame.rb, docs/architecture.md
  - Category: editor
  - Added: 2026-11-09

  ### carat/adapters/sgr_table.rb:70: the helpers basic, color (81), level (113), and distance (sprint-22 sweep quality)

  - Location: `carat/adapters/sgr_table.rb:70`
  - Why: the helpers basic, color (81), level (113), and distance (124) are public class methods used only inside SgrTable
  - Fix: private_class_method them, keeping from_theme, sequence, and index_256 public
  - Category: editor
  - Added: 2026-11-20
  - Merged: ### the helpers basic, color, level (113), and distance are at carat/adapters/sgr_table.rb:70 (sprint-30 sweep quality, note 80)
  - Location: carat/adapters/sgr_table.rb:70
  - Why: the helpers basic, color, level (113), and distance are public class methods, and SymbolOutline's walk, keep, and line_of (carat/adapters/symbol_outline.rb) likewise, widening their surface beyond what the map lists
  - Fix: private_class_method for each helper
  - Also: carat/adapters/symbol_outline.rb

  From docs/backlog/carat/adapters/whitespace_marks.rb.md (1):

  ### Trailing whitespace marks stop at a tab (sprint-24 review and sweep quality)

  - Location: `carat/adapters/whitespace_marks.rb:86`
  - Why: the trailing run backs up over spaces only, while Neovim's drawline backs over spaces and tabs, so in `a  <Tab>` the two spaces get no trail mark; `docs/compatibility.md` and `test/adapters_whitespace_marks.rb` do not say so.
  - Fix: back over 9 and 32 while marking only spaces, with a table row, or list the difference in `docs/compatibility.md`.
  - Also: docs/compatibility.md, test/adapters_whitespace_marks.rb
  - Category: editor
  - Added: 2026-11-21

  From docs/queue-feature.md, Pool item 3, the whole line (it leaves the queue; the NO_COLOR bytes heading is this task's, the 16-colour StatusLine heading task 11's, and TERM=xterm is in docs/sprints/sprint.20261204T221835Z.md):

  3. `terminal-colors` (T6, estimated medium, Presenters): ui-groups-c's 3 findings: NO_COLOR still writes `38;5;`, 16-color StatusLine and StatusLineDim differ by bold only, `TERM=xterm` read as 256.

## Task 9: The input controller's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 7 entries: docs/backlog/carat/adapters/input_controller.rb.md (7)
- Heading: ## The read timeout cut to a notification's deadline has no test; ## The start screen check calls handle in both branches; ## InputController hand-writes a reader and repeats a call; ### Asynchronous language features have no extension point (architecture-review H2); ### Pump writes handle (sprint-20 sweep quality, input_controller.rb:134); ### carat/adapters/input_controller.rb:134: duplication: both branches call handle(state, @decoder.feed(bytes)), the start-screen branch (sprint-22 sweep quality); ### pump calls handle(state, @decoder.feed(bytes)) in the start-screen branch and at carat/adapters/input_controller.rb:135 (sprint-26 sweep quality, note 14)
- Where: carat/adapters/input_controller.rb:1 to :279 (279 lines at f2b7a94), its entries citing :62, :128, :134, :135, :152 as of their writing
- Accepted when: each of the 7 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an adapters_input_controller_background row or a test file of its own (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (7):
  From docs/backlog/carat/adapters/input_controller.rb.md (7):

  ## The read timeout cut to a notification's deadline has no test

  - Where: `carat/adapters/input_controller.rb` line 152, at the `feedback` change; only the harness pump is exercised. Quality advisory of `feedback`.
  - Why it matters: a regression that waits the full timeout leaves a notification on screen past its deadline unnoticed.
  - Fix outline: have the terminal double record the timeout of `read_key` and assert it is cut while a notice shows.
  - Category: editor
  - Added: 2026-11-09

  ## The start screen check calls handle in both branches

  - Where: `carat/adapters/input_controller.rb:128`. Periodic quality.
  - Why it matters: duplicated call.
  - Fix outline: dismiss when shown, then one handle call. Backlog batches (dead code).
  - Category: editor
  - Added: 2026-11-10

  ## InputController hand-writes a reader and repeats a call

  - Where: `carat/adapters/input_controller.rb:128`, `:137`. Periodic quality advisory.
  - Fix outline: `attr_reader :decoder #: KeyDecoder`; dismiss first, then one `handle`. Backlog batches (copies).
  - Category: editor
  - Added: 2026-11-10

  ### Asynchronous language features have no extension point (architecture-review H2)

  Location: `carat/adapters/input_controller.rb:62` (constructor takes `show_completion`, `show_hover`, `show_definition`, `show_signature`, `signature`); `carat/use_cases/handle_key.rb:92-105` (`follow_hover`, `follow_definition`, `follow_signature`, `follow_palette`). Why: each new feature of this kind (references, rename) widens two constructors, the assembly, and the idle and after-key paths by hand, and the order answers are shown or floats followed is implicit. Fix outline: an ordered list of idle steps (`call(state)` answering whether it showed something) and one of after-key followers, filled by each feature's `register` like the action table, so `InputController` and `HandleKey` walk a list.
  - Also: carat/use_cases/handle_key.rb
  - Category: editor
  - Added: 2026-11-15

  ### Pump writes handle (sprint-20 sweep quality, input_controller.rb:134)

  - Location: `carat/adapters/input_controller.rb:134`
  - Why: pump writes handle(state, @decoder.feed(bytes)) twice around the start screen's dismissal
  - Fix: dismiss when showing, remember it, and return handle(...) || dismissed once
  - Category: editor
  - Added: 2026-11-19

  ### carat/adapters/input_controller.rb:134: duplication: both branches call handle(state, @decoder.feed(bytes)), the start-screen branch (sprint-22 sweep quality)

  - Location: `carat/adapters/input_controller.rb:134`
  - Why: duplication: both branches call handle(state, @decoder.feed(bytes)), the start-screen branch only adding dismiss and a forced true
  - Fix: dismiss when showing, then return handle(...) || dismissed
  - Category: editor
  - Added: 2026-11-20

  ### pump calls handle(state, @decoder.feed(bytes)) in the start-screen branch and at carat/adapters/input_controller.rb:135 (sprint-26 sweep quality, note 14)

  - Location: carat/adapters/input_controller.rb:135
  - Why: pump calls handle(state, @decoder.feed(bytes)) in the start-screen branch and again after it
  - Fix: dismiss the start screen when it shows, then one handle call, returning true when it was dismissed
  - Category: editor
  - Added: 2026-11-22

## Task 10: The command grammar's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 13 entries: docs/backlog/carat/domain/command_grammar.rb.md (13); docs/queue-backlog.md Pool item 8, the Sweep-32 groups (`keymap-grammar-tidy`'s note 10 here; `use-case-dups` in task 15; `domain-tidy` in tasks 5, 13, and 14; it leaves the queue, whole in this task's Entry)
- Heading: ## A typed count grows without a cap; ### accept_visual repeats accept's preamble; ### accept_visual repeats the prelude of accept; ### A count grows without bound; ### The typed count has no cap and MAX_COUNT is written twice; ### The normal-mode count has no upper bound (sprint-20 sweep quality, command_grammar.rb:98); ### Accept_visual repeats accept's opening (sprint-20 sweep quality, command_grammar.rb:158); ### carat/domain/command_grammar.rb:98: the count grows without bound (count * 10 + (sprint-22 sweep quality); ### carat/domain/command_grammar.rb:133: duplication: accept and accept_visual (:158) repeat the want-reset cancel (sprint-22 sweep quality); ### The last-key doubled rule could replace the g~~ guu gUU bindings; ### accept and accept_visual repeat the same opening (the want at carat/domain/command_grammar.rb:144 (sprint-26 sweep quality, note 11); ### accept_visual repeats accept's prelude at carat/domain/command_grammar.rb:171 (sprint-28 sweep quality, note 6); ### accept_visual repeats accept's opening (the want reset to :cancel, remember at carat/domain/command_grammar.rb:171 (sprint-32 sweep quality, note 10)
- Where: carat/domain/command_grammar.rb:1 to :271 (271 lines at f2b7a94), its entries citing :97, :98, :103, :133, :144, :158, :163, :171 as of their writing
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a domain_grammar or editor_grammar row (make test-one T=test/NAME.rb), table-driven where it checks a key, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (13):
  From docs/backlog/carat/domain/command_grammar.rb.md (13):

  ## A typed count grows without a cap

  - Where: `digit` in `carat/domain/command_grammar.rb` line 103 and `take` line 191; `Operators.put` in `carat/domain/operators.rb` line 44; the two `MAX_COUNT` copies in `RegisterCount` and `SubstituteArgs`; at 3895e21. Periodic quality blocking. Queue item `editing-counts`. Raised again at 9a92265 (#99 note 35), which adds `carat/use_cases/visual/put_over_selection.rb` line 124.
  - Why it matters: the count is multiplied by the operator count with no limit, so a long count before `p` freezes the editor or exhausts memory, and past 19 digits the 64-bit count wraps.
  - Fix outline: cap counts at Vim's 999999999 through one shared constant replacing both `MAX_COUNT` copies; refuse a put past a limit as Neovim's E1240 does; `domain_grammar` and put rows.
  - Also: carat/domain/operators.rb, carat/use_cases/visual/put_over_selection.rb
  - Category: editor
  - Added: 2026-11-09

  ### accept_visual repeats accept's preamble

  - Location: carat/domain/command_grammar.rb:163 and :138 (sprint-4 sweep, quality advisory).
  - Why: the want check, remember, and search branch are copied.
  - Fix: a shared private preamble returning the early result.
  - Category: editor
  - Added: 2026-11-14

  ### accept_visual repeats the prelude of accept

  - Location: carat/domain/command_grammar.rb:158 against :134 to :143. Sprint-6 sweep, quality advisory. Queue item `input-core-tidy`.
  - Why: duplication: the want check, remember, and search prelude are copied line for line.
  - Fix outline: one private prelude returning the early result or nil, called by both.
  - Category: editor
  - Added: 2026-11-15

  ### A count grows without bound

  - Location: carat/domain/command_grammar.rb:97 (sprint-8 sweep, quality); queued in `core-correctness-b`.
  - Why: digit grows count without a cap and take multiplies the operator count, so a long digit run passes Vim's 999999999 and the 64-bit range, and a huge count can stall an insert repeat.
  - Fix: clamp the count and the product at 999_999_999, with a test in test/domain_grammar.rb.
  - Also: test/domain_grammar.rb
  - Category: editor
  - Added: 2026-11-16

  ### The typed count has no cap and MAX_COUNT is written twice
  - Location: carat/domain/command_grammar.rb:98; carat/domain/register_count.rb:15; carat/domain/substitute_args.rb:27
  - Why: CommandGrammar#digit accumulates with no cap, so a long count overflows Integer, while RegisterCount and SubstituteArgs stop at a duplicated 1_000_000_000. Folded into input-core-tidy.
  - Fix: one domain count limit applied in digit too, with a grammar test.
  - Also: carat/domain/register_count.rb, carat/domain/substitute_args.rb
  - Category: editor
  - Added: 2026-11-17

  ### The normal-mode count has no upper bound (sprint-20 sweep quality, command_grammar.rb:98)

  - Location: `carat/domain/command_grammar.rb:98`
  - Why: the normal-mode count has no upper bound: digit grows count*10 on every typed digit and take multiplies operator_count*count (line 186), so a long run of digits overflows the integer, while RegisterCount and SubstituteArgs cap ex counts at MAX_COUNT
  - Fix: cap the count as they do (stop growing past 1_000_000_000 and clamp the product in take), with a domain_grammar row for a 20-digit count
  - Category: editor
  - Added: 2026-11-19

  ### Accept_visual repeats accept's opening (sprint-20 sweep quality, command_grammar.rb:158)

  - Location: `carat/domain/command_grammar.rb:158`
  - Why: accept_visual repeats accept's opening (the want reset to :cancel, remember, and the :search branch to :prompt)
  - Fix: share one private prologue that both call before their mode-specific part
  - Category: editor
  - Added: 2026-11-19

  ### carat/domain/command_grammar.rb:98: the count grows without bound (count * 10 + (sprint-22 sweep quality)

  - Location: `carat/domain/command_grammar.rb:98`
  - Why: the count grows without bound (count * 10 + digit), unlike SubstituteArgs and RegisterCount, which stop at MAX_COUNT 1_000_000_000; a long typed count overflows the Integer or drives a motion or put loop for ever
  - Fix: stop accumulating at a shared MAX_COUNT, as Vim caps counts, with a grammar test of an over-long count
  - Category: editor
  - Added: 2026-11-20

  ### carat/domain/command_grammar.rb:133: duplication: accept and accept_visual (:158) repeat the want-reset cancel (sprint-22 sweep quality)

  - Location: `carat/domain/command_grammar.rb:133`
  - Why: duplication: accept and accept_visual (:158) repeat the want-reset cancel and the :search prompt prefix
  - Fix: one private prelude returning the symbol or nil, both methods keeping only their mode-specific tail
  - Category: editor
  - Added: 2026-11-20

  ### The last-key doubled rule could replace the g~~ guu gUU bindings

  - Location: `carat/domain/command_grammar.rb`, `LAST_KEY_DOUBLED`, and `config/default.caratrc`, the `keymap.operator_pending ~`, `u`, and `U` lines.
  - Why: two mechanisms give a multi-key operator its doubled form: the grammar's last-key rule for `gc` and operator_pending bindings of `~`, `u`, and `U` for the case operators; one rule would be simpler, but changing the case operators was outside the comment-operator brief (quality self-review).
  - Fix: add the case operators to `LAST_KEY_DOUBLED` (or make the rule hold for every operator of more than one key), drop the three operator_pending lines, and keep the `editor_case_operators` rows for `g~~`, `guu`, and `gUU` passing.
  - Also: config/default.caratrc
  - Category: editor
  - Added: 2026-11-21

  ### accept and accept_visual repeat the same opening (the want at carat/domain/command_grammar.rb:144 (sprint-26 sweep quality, note 11)

  - Location: carat/domain/command_grammar.rb:144
  - Why: accept and accept_visual repeat the same opening (the want reset to :cancel, remember, and the :search prompt branch)
  - Fix: one private helper for the shared start that both call
  - Category: editor
  - Added: 2026-11-22

  ### accept_visual repeats accept's prelude at carat/domain/command_grammar.rb:171 (sprint-28 sweep quality, note 6)

  - Location: carat/domain/command_grammar.rb:171, :145 to :154
  - Why: the want reset, remember, and search branch are written twice.
  - Fix: one private prelude both call, returning :cancel, :prompt, or nil.
  - Category: editor
  - Added: 2026-11-22

  ### accept_visual repeats accept's opening (the want reset to :cancel, remember at carat/domain/command_grammar.rb:171 (sprint-32 sweep quality, note 10)
  - Location: carat/domain/command_grammar.rb:171
  - Why: accept_visual repeats accept's opening (the want reset to :cancel, remember, and the :search prompt, command_grammar.rb:144)
  - Fix: share it in one private step both call, keeping the typed return
  - Category: quality

  From docs/queue-backlog.md, Pool item 8, the whole line (it leaves the queue; `keymap-grammar-tidy`'s sweep note 10 is this task's; `use-case-dups`' 68 and 69 are task 15's; `domain-tidy`'s 20 is task 14's, 41 task 5's, 81 and 82 task 13's):

  8. Sweep-32 groups (T6, estimated medium each; the parts in docs/sprints/sprint.20261204T002453Z.md: 9, 11, 18, 30 to 32, 45, 63, 70 to 73, 78, 83, 85; in docs/sprints/sprint.20261204T215000Z.md: 7, 8, 28, 29, 74, 77, 79, 80; in docs/sprints/sprint.20261204T215001Z.md: 12, 25, 26, 59; in the folder sweeps, docs/sprints/sprint.20261204T221834Z.md to sprint.20261204T221836Z.md: 13, 22, 24, 27, 33, 42 to 44, 56, 57, 61, 65 to 67, 84): `keymap-grammar-tidy` (10), `use-case-dups` (68, 69), `domain-tidy` (20, 41, 81, 82).

## Task 11: The highlight groups' and themes' backlog is triaged and its live entries fixed

- Source: 2 backlog files, 11 entries: docs/backlog/carat/domain/highlight.rb.md (5); docs/backlog/carat/domain/themes.rb.md (6); docs/queue-backlog.md Pool item 4's `messages-tidy-b` (its last backlog part, sweep 40, here; its line in task 6) and docs/queue-feature.md Pool item 3's 16-colour heading (its line in task 8)
- Heading: ## The cursor line doubles the highlight group-id space; ## StatusLineNC is themed but painted by nothing; ## Markup groups widen the plugin API without a version; ## Two comments rewrapped unevenly; ### MESSAGE_WARNING (WarningMsg) is themed (themes.rb:134) but painted by nothing, the at carat/domain/highlight.rb:41 (sprint-32 sweep quality, note 40); ## Themes are chosen only at startup and cannot be tuned; ### Themes.find hand-rolls a linear search; ### facet-palette dropped the brief's PANEL_DIM; ### light_plus LineNrFifth is the teal accent; ### LineNrFifth has no 16-color or NO_COLOR distinction; ### At 16 colors StatusLine and StatusLineDim differ only by bold
- Where: carat/domain/highlight.rb:1 to :327 (327 lines at f2b7a94), its entries citing :3, :41, :163 as of their writing; carat/domain/themes.rb:1 to :963 (963 lines at f2b7a94), its entries citing :470, :482 as of their writing; the palette sprint (#379) rewrote the theme tables as carat-dark, carat-light, and carat-blue, so entries naming light_plus or facet-palette may close as gone; docs/queue-feature.md's `light-theme-contrast` (the light theme's BORDER and SEARCH) is a design question, no backlog entry, and stays in the queue
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a domain_theme, domain_theme_groups, domain_theme_roles, or docs_theme_groups_review row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (11):
  From docs/backlog/carat/domain/highlight.rb.md (5):

  ## The cursor line doubles the highlight group-id space

  - Where: `LIMIT = COUNT * 2` in `carat/domain/highlight.rb` (line 107 at `cursor-shapes`), which doubles every theme array and `SgrTable` entry with it. Quality advisory of `cursor-shapes`.
  - Why it matters: a one-off layer: a second overlay such as ColorColumn or CursorColumn would have to multiply the space again.
  - Fix outline: when the next overlay arrives, generalize to `id = base + layer * COUNT` with a layer count, or record the limit in the design.
  - Merged: ### The cursor line doubles the highlight group-id space
  - Location: `carat/domain/highlight.rb` (`CURSOR_LINE_LAYER`, `FLOAT_LAYER`, `LIMIT`), `carat/domain/themes.rb` (`from_palette`), `carat/adapters/sgr_table.rb` (`from_theme`), `carat/domain/frame.rb` (`lift`); split off from syntax-tidy.
  - Why: every group id has a cursor-line and a float copy, so each theme array and the SGR table hold three times `COUNT` entries and each new layer multiplies the space again; no frame id reaches `LIMIT` today, so no test fails, and shrinking it is a design change of how frames carry layers.
  - Fix: carry the layer in the frame as its own small number beside the group id (or resolve only the groups a layer can reach), building the layered SGR sequences on demand, and keep `test/domain_theme.rb` and `test/adapters_screen_presenter.rb` rows on the layered colors.
  None
  - Also: carat/domain/themes.rb, carat/adapters/sgr_table.rb, carat/domain/frame.rb, test/domain_theme.rb, test/adapters_screen_presenter.rb
  - Category: editor
  - Added: 2026-11-05

  ## StatusLineNC is themed but painted by nothing

  - Where: `STATUS_NC` in `carat/domain/highlight.rb` (line 18 at 22a5de0), its color in `carat/domain/themes.rb` (line 87), and the message of `test/adapters_screen_presenter.rb` (line 181) saying inactive status lines take it. Periodic quality at 22a5de0.
  - Why it matters: `bars` removed the per-window status line, so the group, its theme row, and the test message describe a row that no longer exists.
  - Fix outline: keep it as a name-only Neovim group with a comment saying so and reword the test message, or drop the group, its theme row, and the test row.
  - Also: carat/domain/themes.rb, test/adapters_screen_presenter.rb
  - Category: editor
  - Added: 2026-11-05

  ## Markup groups widen the plugin API without a version

  - Where: `token?` and `token_id` in `carat/domain/highlight.rb` line 163, reached by `Host#syntax_group` (`carat/use_cases/plugins/ui_requests.rb` line 85) and plugin tokens (`carat/use_cases/plugins/plugin_syntax.rb` line 79), at 3895e21; `docs/plugins.md` lines 87 and 116 and `carat/plugin_api.rb` line 713 still say syntax or file-icon groups only. Periodic quality. Queue item `hover-tidy`.
  - Why it matters: plugins can now name the six markup groups while `PluginApi::VERSION` stays 2.4 and the docs deny it, an undocumented widening.
  - Fix outline: bound both below the first markup group, or document it with a minor bump to 2.5 and a `use_cases_plugin_syntax` row.
  - Also: carat/use_cases/plugins/ui_requests.rb, carat/use_cases/plugins/plugin_syntax.rb, docs/plugins.md, carat/plugin_api.rb
  - Category: editor
  - Added: 2026-11-09

  ## Two comments rewrapped unevenly

  - Where: `carat/domain/highlight.rb:3` (lines 6-7 and 12-13 stop at 37 to 50 columns) and `carat/use_cases/ex/set_command_handler.rb:17` (about 95 columns). Periodic quality advisories at d0d783c.
  - Why it matters: comment blocks wrap at 72 columns elsewhere.
  - Fix outline: rewrap both paragraphs. Queue item: backlog batches, comment wraps.
  - Also: carat/use_cases/ex/set_command_handler.rb
  - Category: editor
  - Added: 2026-11-11

  ### MESSAGE_WARNING (WarningMsg) is themed (themes.rb:134) but painted by nothing, the at carat/domain/highlight.rb:41 (sprint-32 sweep quality, note 40)
  - Location: carat/domain/highlight.rb:41
  - Why: MESSAGE_WARNING (WarningMsg) is themed (themes.rb:134) but painted by nothing, the state that got MoreMsg removed in #336
  - Fix: remove it with its theme row and docs, or paint it
  - Category: quality

  From docs/backlog/carat/domain/themes.rb.md (6):

  ## Themes are chosen only at startup and cannot be tuned

  - Where: `Carat::Domain::Themes` in `carat/domain/themes.rb` holds the four palettes since `theme-tokens`, chosen once at startup by the `option.theme` and `option.background` lines; there is no `:colorscheme`, no `:highlight`, no `:set background`, and no theme lines in the configuration.
  - Why it matters: users expect to switch or tune a color scheme without restarting or rebuilding; the user and project configuration files can only name a shipped palette.
  - Fix outline: read `theme.<name>.<group>` lines from the configuration files (foreground, background, 256-color and 16-color values, and attributes as words, applied over a shipped palette), add `:colorscheme name` and `:set background=` that rebuild the screen presenter's SGR table and redraw, and `:highlight Group guifg=... ctermfg=...` for single groups.
  - Category: editor
  - Added: 2026-11-05

  ### Themes.find hand-rolls a linear search
  - Location: carat/domain/themes.rb:470
  - Why: find hand-rolls a linear search and recomputes DEFAULT's index on every call, where Array#index already serves this under carat/ (plugin_ui.rb:84); quality advisory (simplicity) from carat-palette-b.
  - Fix: index = NAMES.index(name), falling back to NAMES.index(DEFAULT) when nil, and drop the while loop.
  - Category: editor
  - Added: 2026-11-15

  ### facet-palette dropped the brief's PANEL_DIM
  - Location: `carat/domain/themes.rb` (no PANEL_DIM role, no #a4aabd, at caf4532ac051; DIM 0x5c6173 at line 269)
  - Why: facet-palette's brief pinned PANEL_DIM #a4aabd / #5c6173 and its acceptance asked theme rows pinning each value; round 2 removed it on a re-raised advisory (retro 11), so the merged palette misses a value the user's Facet plan named.
  - Fix: restore the PANEL_DIM role on carat-dark and carat-light with the pinned values; accepted when theme rows pin both. Queued with `ui-groups`.
  - Category: editor
  - Added: 2026-11-18

  ### light_plus LineNrFifth is the teal accent
  - Location: carat/domain/themes.rb:482 (LIGHT_PLUS DIM 0x1f6b82, FAINT gray)
  - Why: LineNrFifth maps to DIM, so in light_plus every fifth number is an accent color rather than a dim gray step.
  - Fix: map LineNrFifth to a gray in light_plus or record the choice in the design.
  - Category: editor
  - Added: 2026-11-19

  ### LineNrFifth has no 16-color or NO_COLOR distinction
  - Location: carat/domain/themes.rb (the LineNrFifth row)
  - Why: under 16 colors and NO_COLOR every fifth relative number looks like the others.
  - Fix: give it a bold attribute or a basic-index accent there.
  - Category: editor
  - Added: 2026-11-19

  ### At 16 colors StatusLine and StatusLineDim differ only by bold
  - Location: `carat/domain/themes.rb` (the `STATUS` and `STATUS_DIM` rows), `carat/adapters/sgr_table.rb`
  - Why: the bytes at `TERM=xterm-color` are `\e[0;1;30;47m` and `\e[0;30;47m`, the same foreground and background; a terminal that draws bold as bright, as xterm does by default, shows the file name in a lighter color than the quiet text, the reverse of the design's order
  - Fix: give `STATUS_DIM` a 16-color foreground of its own (bright black on the bar's background, as `TabLine` has) and add a sequence row for it in `test/adapters_screen_presenter.rb`
  - Also: carat/adapters/sgr_table.rb, test/adapters_screen_presenter.rb
  - Category: editor
  - Added: 2026-11-24

  From docs/queue-backlog.md, Pool item 4, its `messages-tidy-b` part (sweep 40, MESSAGE_WARNING, this task's; the history rule in two callers is in docs/sprints/sprint.20261204T221835Z.md; it leaves the line, whose whole text is in task 6's Entry)

  From docs/queue-feature.md, Pool item 3, its 16-colour StatusLine part (this task's; the line whole is in task 8's Entry)

## Task 12: The plugin API's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 9 entries: docs/backlog/carat/plugin_api.rb.md (9); docs/queue-backlog.md Pool item 9's `plugin-api-requests` (its last two headings here; it leaves the line, whole in this task's Entry) and Pool item 6's `recent-files-tidy` Host#recent_files comment (its line in task 2)
- Heading: ## The plugin API cannot read or set the visual selection; ## Plugins cannot highlight ranges or add virtual text; ## Two open_scratch comments are not rewrapped; ## No test pins the port bases that answer failure values; ## Docs drift at #96; ### The plugin API file mixes four concerns (architecture-review M3); ### PluginApi::FileIcons.group_of has no caller; ### Command#args? and Edit#insertion? have no caller; ### The Host#recent_files comment still says since the editor started
- Where: carat/plugin_api.rb:1 to :1280 (1280 lines at f2b7a94), its entries citing :125, :448, :478, :480, :622, :630 as of their writing; the git sprint (docs/sprints/sprint.20261202T134859Z.md, merged as #365) cited "Plugins cannot highlight ranges or add virtual text" without moving it, held here; sweep two's task 9 (docs/sprints/sprint.20261204T215000Z.md) set aside the plugin_api.rb part of its capture-deadline entries while Glass warm round 2 had not merged: round 2 has merged, so sweep two makes that part with its own entries and this task does not repeat it
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an editor_plugins or use_cases_plugins row, or a test/lint.rb row for a surface rule (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (9):
  From docs/backlog/carat/plugin_api.rb.md (9):

  ## The plugin API cannot read or set the visual selection

  - Where: `Carat::PluginApi::Host` and `BufferView` in `carat/plugin_api.rb`, and the requests in `carat/use_cases/plugins/buffer_requests.rb`; `docs/architecture.md` section 9.1 lists reading the selection and setting one among the requests a plugin can make.
  - Why it matters: the visual modes keep each window's selection (its anchor, the cursor, and the kind from the mode, plus the last selection for `gv`), but a plugin cannot see it, so a plugin action bound in a visual map (a formatter, a comment toggle, a finder seeded with the selected text) has no way to know what was selected. The `visual-modes` change left the API at 1.1, because the plugin API was outside its scope.
  - Fix outline: add the selection to `BufferView` (kind, anchor row and column, cursor row and column, `""` kind outside visual mode) and a `set_selection(kind, from_row, from_col, to_row, to_col)` request validated like `move_cursor`, bump the minor of `PluginApi::VERSION`, and document both in `docs/plugins.md`.
  - Also: carat/use_cases/plugins/buffer_requests.rb, docs/architecture.md, docs/plugins.md
  - Category: plugins
  - Added: 2026-10-31

  ## Plugins cannot highlight ranges or add virtual text

  - Where: the plugin API in `carat/plugin_api.rb` and the frame presenter in `carat/adapters/frame_presenter.rb`; `syntax-highlighting` gave plugins tokenizers for whole filetypes and `Host#syntax_group`, but no request to color an arbitrary range of a buffer or to show text that is not in it.
  - Why it matters: the explorer's marked line, search matches from a finder, diagnostics underlines, and git blame all need a range highlight or virtual text that is not part of the language's tokens; section 9.1 of `docs/architecture.md` lists them.
  - Fix outline: add `add_highlight(buffer, row, from_col, to_col, group)` and `clear_highlights(buffer)` per plugin, kept in a per-buffer layer moved by the splice like the sign layers, and painted by the frame presenter after the tokens; a virtual text layer of the same shape after it; bump the API minor.
  - Also: carat/adapters/frame_presenter.rb, docs/architecture.md
  - Category: plugins
  - Added: 2026-11-03

  ## Two open_scratch comments are not rewrapped

  - Where: the `open_scratch` comments in `carat/plugin_api.rb` line 480 (111 characters) and `carat/use_cases/plugins/window_requests.rb` line 69, at edaf2c2. Quality advisory in `layout-slots`.
  - Why it matters: they break their files' wrap width.
  - Fix outline: rewrap both at the file's width.
  - Also: carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-09

  ## No test pins the port bases that answer failure values

  - Where: `Host#stat` (`carat/plugin_api.rb:622`), `Host#icon` (`carat/plugin_api.rb:630`), and `FilePort#stat` (`carat/ports/file_port.rb:45`), changed by `spinel-bump` from raising to answering a missing or failed value as the f34005bf workaround. Quality advisory at spinel-bump.
  - Why it matters: nothing asserts the new base answers, so the workaround is invisible to a reader of the tests and could be reverted, or kept past the fix, by accident.
  - Fix outline: add an assertion that a bare base answers missing or failed (or a lint exemption list naming the three methods), removed deliberately in the bump that clears the f34005bf entry.
  - Also: carat/ports/file_port.rb
  - Category: plugins
  - Added: 2026-11-10

  ## Docs drift at #96

  - Where: `carat/plugin_api.rb:448` (Host comment says every method raises, stale since `stat` and `icon` answer values); `docs/codebase-map.md:89`, `:93`, `:197` omit `Config#count`, three `RcParser` helpers, and `LastSearch#touch`; CLAUDE.md and `docs/codebase-map.md:649` state the override rule without the `-> void` exception `docs/spinel-notes.md:39` allows.
  - Why it matters: readers and agents follow stale rules and an incomplete map.
  - Fix outline: correct the comment, add the names, state the exception. Queue item `docs-index`.
  - Also: docs/codebase-map.md, CLAUDE.md, docs/spinel-notes.md
  - Category: plugins
  - Added: 2026-11-10

  ### The plugin API file mixes four concerns (architecture-review M3)

  Location: `carat/plugin_api.rb` (888 lines): request and response values, the `Host` and `Plugin` bases, `Paths`, and `FileIcons`. Why: it is the one file a plugin author reads, and the API reference is buried among path functions and an icon table. Fix outline: keep `carat/plugin_api.rb` as the one file a plugin requires, requiring one file per concern from a `plugin_api` directory beside it (values, host, plugin, paths, file icons), and widen the lint's plugin rule to that directory.
  - Category: plugins
  - Added: 2026-11-15

  ### PluginApi::FileIcons.group_of has no caller
  - Location: carat/plugin_api.rb:478; carat/plugins/explorer/file_icons.rb:12, plugin.rb:451-455
  - Why: the explorer reads GROUPS through its own alias while the map calls group_of shared. Folded into architecture-docs.
  - Fix: have Explorer#icon_groups call group_of and drop the alias, or remove group_of.
  - Also: carat/plugins/explorer/file_icons.rb
  - Category: plugins
  - Added: 2026-11-17

  ### Command#args? and Edit#insertion? have no caller
  - Location: carat/plugin_api.rb:125, :142
  - Why: no plugin, host code, or test calls them. Folded into architecture-docs.
  - Fix: cover them in test/use_cases_plugins.rb as API, or remove them with a minor version note.
  - Also: test/use_cases_plugins.rb
  - Category: plugins
  - Added: 2026-11-17

  ### The Host#recent_files comment still says since the editor started
  - Location: `carat/plugin_api.rb` (`Host#recent_files`, from 2.14)
  - Why: the comment says the list holds the files shown since the editor started; it now also holds the files earlier runs kept and shows each path relative to the working directory below it and absolute elsewhere. Editing the plugin API file is a plugin API change, which this change does not make.
  - Fix: reword the comment (the files shown since the editor started and those an earlier run kept, each path relative below the working directory, absolute elsewhere) in a change that may touch `carat/plugin_api.rb`, with the `docs/plugins.md` line if any.
  - Also: docs/plugins.md
  - Category: plugins
  - Added: 2026-11-23

  From docs/queue-backlog.md, Pool item 9, its `plugin-api-requests` part (the visual selection and highlight ranges headings, this task's; the many-method classes and host-move headings are in docs/sprints/sprint.20261204T215000Z.md; it leaves the line), the line whole as it stood:

  9. `drivers-lsp-lows-b` (T3 Lows, estimated large, pushed back 9, reason: Device drivers not picked, critical a carat/drivers/disk_files.rb; its four process_runner.rb headings planned into docs/sprints/sprint.20261204T215000Z.md, its ShowHover heading into docs/sprints/sprint.20261204T215002Z.md); `config-guards-c`, `-e`, `-f` (the Spinel empty-array heading of -c and -f planned into docs/sprints/sprint.20261204T215000Z.md), `sweep-bugs` (its operate.rb:212 part, sweep 29, into docs/sprints/sprint.20261204T215000Z.md), `editing-tidy`, `explorer-sweep`, `cmdline-tidy` (its two complete_command_line.rb headings into docs/sprints/sprint.20261204T215001Z.md), `docs-currency` (T6, estimated medium each); `plugin-api-requests` (T5, estimated large; its host-move heading into docs/sprints/sprint.20261204T215000Z.md).

  From docs/queue-backlog.md, Pool item 6, its `recent-files-tidy` Host#recent_files comment (this task's; the line whole is in task 2's Entry)

## Task 13: The git signs plugin's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 16 entries: docs/backlog/carat/plugins/git_signs/plugin.rb.md (16); docs/queue-backlog.md Pool item 8's `domain-tidy` notes 81 and 82 (its line in task 10)
- Heading: ### git_signs tests counts.length == 2 twice; ### BRANCH and COUNTS repeat git_signs' safety arguments; ### git_signs detects a timed-out capture by matching a message suffix spelled twice; ### git_signs buffer_close drop has no test; ### git_signs keeps old signs when a buffer's relative path becomes empty; ### git_signs head_key is empty in a linked worktree or a repository subdirectory; ### git_signs counts stay stale after a fetch; ### git_signs shows no signs for a file committed empty; ### git_signs runs git on every focus outside a repository root (sprint-16 sweep quality); ### git_signs keeps four parallel arrays (sprint-16 sweep quality); ### carat/plugins/git_signs/plugin.rb:195: head_key reads .git/HEAD under the working directory, so in (sprint-22 sweep quality); ### GitSigns repeats its safe git prefix (sprint-24 sweep quality); ### Git signs vanish on a detached HEAD at carat/plugins/git_signs/plugin.rb:141 (sprint-28 sweep quality, note 29); ### A refused HEAD blob marks every line added at carat/plugins/git_signs/plugin.rb:180 (sprint-28 sweep quality, note 30); ### duplication: BRANCH, COUNTS, and TEXT each spell the same git at carat/plugins/git_signs/plugin.rb:43 (sprint-32 sweep quality, note 81); ### four parallel arrays (@buffers, @keys, @paths, @texts) kept in step at carat/plugins/git_signs/plugin.rb:275 (sprint-32 sweep quality, note 82)
- Where: carat/plugins/git_signs/plugin.rb:1 to :471 (471 lines at f2b7a94), its entries citing :27, :43, :65, :76, :127, :128, :141, :149, :180, :195, :275 as of their writing; the git sprint (#365) cited "BRANCH and COUNTS repeat git_signs' safety arguments" without moving it, held here; sweep two's tasks 1 and 9 set aside their git_signs parts (the relative PATH and the capture deadline) while Glass warm round 2 had not merged: round 2 has merged, so sweep two makes them with its own entries and this task does not repeat them
- Accepted when: each of the 16 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an editor_git_signs, editor_git_signs_stale, editor_git_signs_tasks, or plugins_git_signs_diff row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (16):
  From docs/backlog/carat/plugins/git_signs/plugin.rb.md (16):

  ### git_signs tests counts.length == 2 twice
  - Location: carat/plugins/git_signs/plugin.rb:76
  - Why: the same condition is tested twice.
  - Fix: return early with the branch text when counts.length != 2, then read both counts.
  - Category: plugins
  - Added: 2026-11-16

  ### BRANCH and COUNTS repeat git_signs' safety arguments

  - Location: carat/plugins/git_signs/plugin.rb:27, :28. Sprint-11 review, quality advisory.
  - Why: both repeat the same four safety words (-c protocol.ext.allow=never -c core.fsmonitor=false), so a third git command, such as the diff capture of git-signs-status-b, could leave them out.
  - Fix outline: build both from one safety prefix constant, as test/editor_git_signs.rb already holds SAFE.
  - Also: test/editor_git_signs.rb
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs detects a timed-out capture by matching a message suffix spelled twice
  - Location: carat/plugins/git_signs/plugin.rb (TIMEOUT, the timeout check in run) and carat/use_cases/plugins/file_requests.rb (the run_program failure message)
  - Why: the plugin recognizes a timeout only by the suffix "ran past 2 seconds", which file_requests.rb writes again as a literal that also restates ProcessRunner::CAPTURE_SECONDS, so rewording the message or changing the deadline silently disables the back-off and every later event stalls again.
  - Fix: name the suffix once as a PluginApi constant that run_program builds its message from and the plugin matches, deriving the seconds from the one deadline constant.
  - Also: carat/use_cases/plugins/file_requests.rb
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs buffer_close drop has no test
  - Location: carat/plugins/git_signs/plugin.rb (the buffer_close subscription and drop), test/editor_git_signs.rb
  - Why: forgetting a closed buffer's HEAD text and clearing its signs is new behavior with no test, so a regression that keeps stale text or leaks held texts would pass the suite.
  - Fix: add an editor_git_signs case that closes a buffer and checks that a reopen at the same HEAD key captures the text again.
  - Also: test/editor_git_signs.rb
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs keeps old signs when a buffer's relative path becomes empty
  - Location: carat/plugins/git_signs/plugin.rb (focus and save return early on an empty relative_path)
  - Why: a buffer renamed to a path outside the working directory (for example under an explorer root elsewhere) keeps its previous signs and held HEAD text, against the rule that a buffer outside the working directory shows no sign.
  - Fix: call drop(buffer) when relative_path is empty, with an editor_git_signs case covering the rename.
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs head_key is empty in a linked worktree or a repository subdirectory
  - Location: carat/plugins/git_signs/plugin.rb (head_key)
  - Why: when .git is a file (a git worktree) or the working directory is below the repository root, the key is always empty, so every focus runs three git commands, and one timed-out capture stops git for the whole session because the empty key never changes.
  - Fix: follow the gitdir: line of a .git file and search upward for the repository root, or record the limit in docs/compatibility.md and the git-status spec and let a timeout back off for a bounded time instead of until a key change.
  - Also: docs/compatibility.md
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs counts stay stale after a fetch

  - Location: carat/plugins/git_signs/plugin.rb:127 (sprint-12 review, quality).
  - Why: the focus fast path skips the COUNTS run, but a git fetch moves refs/remotes and FETCH_HEAD, which head_key does not read, so ahead and behind counts stay stale until the next open or save, where before sprint 12 every focus refreshed them.
  - Fix outline: add the upstream ref's or FETCH_HEAD's stamp to head_key, or state the trade-off in openspec/specs/git-status/spec.md.
  - Also: openspec/specs/git-status/spec.md
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs shows no signs for a file committed empty

  - Location: carat/plugins/git_signs/plugin.rb:149 (sprint-12 review, quality).
  - Why: an empty blob and a file not in HEAD both come back empty from run(), and show_signs returns on no head lines, so an edited file committed empty shows no signs although LineDiff marks it all added.
  - Fix outline: record whether cat-file succeeded beside the held text and pass an empty HEAD as zero lines, with a test/editor_git_signs.rb row.
  - Also: test/editor_git_signs.rb
  - Category: plugins
  - Added: 2026-11-17

  ### git_signs runs git on every focus outside a repository root (sprint-16 sweep quality)

  - Location: carat/plugins/git_signs/plugin.rb:128
  - Why: the no-git focus shortcut needs a non-empty HEAD key, so from a repository subdirectory every window_focus runs symbolic-ref, rev-list, and cat-file on the editor thread, each up to 2 s, and outside a repository a symbolic-ref per focus; untested.
  - Fix outline: remember an empty key and skip a focus whose text is held, or settle the git dir once at activate, with a test.
  - Category: plugins
  - Added: 2026-11-18

  ### git_signs keeps four parallel arrays (sprint-16 sweep quality)

  - Location: carat/plugins/git_signs/plugin.rb:65 (@buffers, @keys, @paths, @texts).
  - Why: keep, drop, held?, and held_text must keep four arrays in step.
  - Fix outline: one small Struct record per held buffer in one list.
  - Category: plugins
  - Added: 2026-11-18

  ### carat/plugins/git_signs/plugin.rb:195: head_key reads .git/HEAD under the working directory, so in (sprint-22 sweep quality)

  - Location: `carat/plugins/git_signs/plugin.rb:195`
  - Why: head_key reads .git/HEAD under the working directory, so in a git worktree (where .git is a file) or a subdirectory of a repository the key is always empty and every window_focus runs git up to three times on the editor thread, since the focus shortcut at line 128 needs a non-empty key
  - Fix: resolve the git directory once on activation (git rev-parse --git-dir) and key on it
  - Category: plugins
  - Added: 2026-11-20

  ### GitSigns repeats its safe git prefix (sprint-24 sweep quality)

  - Location: `carat/plugins/git_signs/plugin.rb:43`
  - Why: BRANCH, COUNTS, and TEXT each spell the protocol and fsmonitor options.
  - Fix: one SAFE_GIT prefix constant.
  - Category: plugins
  - Added: 2026-11-21

  ### Git signs vanish on a detached HEAD at carat/plugins/git_signs/plugin.rb:141 (sprint-28 sweep quality, note 29)

  - Location: carat/plugins/git_signs/plugin.rb:43, :141
  - Why: BRANCH is `symbolic-ref -q HEAD`, empty on a detached HEAD, and refresh drops the signs then, so a rebase, bisect, or tag checkout shows none though HEAD resolves.
  - Fix: decide the signs on HEAD resolving and only the segment on the branch, with a detached-HEAD test.
  - Category: plugins
  - Added: 2026-11-22

  ### A refused HEAD blob marks every line added at carat/plugins/git_signs/plugin.rb:180 (sprint-28 sweep quality, note 30)

  - Location: carat/plugins/git_signs/plugin.rb:180
  - Why: run answers "" for every failure, so a tracked file whose HEAD blob run_program refuses (not UTF-8) is diffed against empty text.
  - Fix: tell a refused or failed cat-file from a file missing at HEAD and show no signs for the former, with a test.
  - Category: plugins
  - Added: 2026-11-22

  ### duplication: BRANCH, COUNTS, and TEXT each spell the same git at carat/plugins/git_signs/plugin.rb:43 (sprint-32 sweep quality, note 81)
  - Location: carat/plugins/git_signs/plugin.rb:43
  - Why: duplication: BRANCH, COUNTS, and TEXT each spell the same git -c protocol.ext.allow=never -c core.fsmonitor=false prefix, so a fourth command or a new hardening option must be added three times
  - Fix: one GIT constant holding the prefix and the commands built as GIT + [...]
  - Category: quality

  ### four parallel arrays (@buffers, @keys, @paths, @texts) kept in step at carat/plugins/git_signs/plugin.rb:275 (sprint-32 sweep quality, note 82)
  - Location: carat/plugins/git_signs/plugin.rb:275
  - Why: four parallel arrays (@buffers, @keys, @paths, @texts) kept in step by keep, drop, held?, and held_text
  - Fix: one list of a small held-text record (buffer, key, path, text) with a typed reader, as PluginEntries does
  - Category: quality

  From docs/queue-backlog.md, Pool item 8, its `domain-tidy` sweep notes 81 and 82 (BRANCH, COUNTS, TEXT and the four parallel arrays, this task's; the line whole is in task 10's Entry)

## Task 14: The discovery use cases' backlog, the palette and the key hints, is triaged and its live entries fixed

- Source: 2 backlog files, 14 entries: docs/backlog/carat/use_cases/discovery/follow_palette.rb.md (10); docs/backlog/carat/use_cases/discovery/show_key_hints.rb.md (4); docs/queue-backlog.md Pool item 9's `sweep-bugs` (its last part, follow_palette.rb:212, here; it leaves the line, whole in task 12's Entry) and Pool item 8's `domain-tidy` note 20 (its line in task 10)
- Heading: ### carat/use_cases/discovery/follow_palette.rb:177 styles re-derives the palette row layout; ### carat/use_cases/discovery/follow_palette.rb:235 private code point count in a use case; ### carat/use_cases/discovery/follow_palette.rb:193 ex command colon skip in mark untested; ### carat/use_cases/discovery/follow_palette.rb:94 score and field repeat one comparison; ## Palette tokens shift on a description that is not UTF-8; ### FollowPalette#pad keeps a ternary ljust makes unneeded (sprint-13 quality); ### styles pushes the name column end, char_count(line, bytes_within(line, room at carat/use_cases/discovery/follow_palette.rb:212 (sprint-26 sweep quality, note 15); ### char_count re-implements the count of UTF-8 lead bytes that at carat/use_cases/discovery/follow_palette.rb:274 (sprint-26 sweep quality, note 16); ### A query wider than its float is cut, not scrolled; ### char_count, a UTF-8 character count of a byte prefix, is at carat/use_cases/discovery/follow_palette.rb:290 (sprint-32 sweep quality, note 20); ## The key hints keep two column guards that disagree (float-placement, quality advisory); ## menu-hints quality advisory at carat/use_cases/discovery/show_key_hints.rb:112; ## menu-hints quality advisory at carat/use_cases/discovery/show_key_hints.rb:131; ### The hints read only the editor keymap (sprint-20 sweep quality, show_key_hints.rb:63)
- Where: carat/use_cases/discovery/follow_palette.rb:1 to :368 (368 lines at f2b7a94), its entries citing :94, :177, :193, :212, :235, :240, :274, :290, :306, :314 as of their writing; carat/use_cases/discovery/show_key_hints.rb:1 to :313 (313 lines at f2b7a94), its entries citing :63, :112, :125, :131 as of their writing
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, an editor_palette, editor_palette_columns, or editor_key_hints row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 2 backlog files (14):
  From docs/backlog/carat/use_cases/discovery/follow_palette.rb.md (10):

  ### carat/use_cases/discovery/follow_palette.rb:177 styles re-derives the palette row layout

  Duplication: styles re-derives the layout rows already built (room at 159 and 180, the name cut again, the description column's start from the padding arithmetic). Fix: build each row's tokens in the rows loop from the cells it just padded, or share one column helper.
  - Category: editor
  - Added: 2026-11-14

  ### carat/use_cases/discovery/follow_palette.rb:235 private code point count in a use case

  Duplication: char_count re-implements the code point count Domain::MarkdownText.char_count and Domain::Utf8.size_at already give, in a use case. Fix: add a prefix count to Domain::Utf8 (or call MarkdownText.char_count on the byteslice) and drop the private copy.
  - Category: editor
  - Added: 2026-11-14

  ### carat/use_cases/discovery/follow_palette.rb:193 ex command colon skip in mark untested

  Test gap: the skip path of mark for an ex command's leading colon (a match on :write, offset by one character) has no test. Fix: add an editor_palette case typing an ex name and checking the marked cells start after the colon.
  - Category: editor
  - Added: 2026-11-14

  ### carat/use_cases/discovery/follow_palette.rb:94 score and field repeat one comparison

  Simplicity: score and field each repeat the a >= b comparison. Fix: one if a >= b branch setting both.
  - Category: editor
  - Added: 2026-11-14

  ## Palette tokens shift on a description that is not UTF-8

  - Where: `char_count` in `carat/use_cases/discovery/follow_palette.rb:240`. Sprint-3 quality review.
  - Why it matters: `char_count` counts every byte that is not a continuation byte, while the frame decodes token columns with `Utf8`, which counts a lone continuation byte or a broken sequence as one replacement character each, so a plugin description holding such bytes shifts its `PmenuMatch` and `PmenuExtra` tokens by one or more columns.
  - Fix outline: count characters the way the decoder does (one shared count beside `Utf8.size_at`), with a palette test whose description is not UTF-8. Queue item `palette-tidy`.
  - Category: editor
  - Added: 2026-11-14

  ### FollowPalette#pad keeps a ternary ljust makes unneeded (sprint-13 quality)
  - Location: carat/use_cases/discovery/follow_palette.rb:306.
  - Why: ljust returns a copy when the width is not larger than the length (sp_str_ljust returns sp_str_dup), so the ternary adds nothing.
  - Fix: cell.ljust(cell.length + width - used). Queue item `ui-code-tidy`.
  - Category: editor
  - Added: 2026-11-17

  ### styles pushes the name column end, char_count(line, bytes_within(line, room at carat/use_cases/discovery/follow_palette.rb:212 (sprint-26 sweep quality, note 15)

  - Location: carat/use_cases/discovery/follow_palette.rb:212
  - Why: styles pushes the name column end, char_count(line, bytes_within(line, room + NAME_WIDTH)), as the token length, but SyntaxLine tokens are (start, length, group) triples, so the PmenuExtra run starts at the name column and runs room further, over the key column, against the comment that it ends at the key; test/editor_palette.rb checks only name and description cells
  - Fix: push that end minus from, and add a test that the key column keeps Pmenu or PmenuSel
  - Also: test/editor_palette.rb
  - Category: editor
  - Added: 2026-11-22

  ### char_count re-implements the count of UTF-8 lead bytes that at carat/use_cases/discovery/follow_palette.rb:274 (sprint-26 sweep quality, note 16)

  - Location: carat/use_cases/discovery/follow_palette.rb:274
  - Why: char_count re-implements the count of UTF-8 lead bytes that json_rpc_language_gateway.rb:1175 and visit_target.rb:210 also hand-roll
  - Fix: one Utf8.char_count(text, bytes) in carat/domain/utf8.rb used by all three
  - Also: carat/domain/utf8.rb
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### carat/use_cases/discovery/follow_palette.rb:274: duplication: char_count re-implements the UTF-8 character count of a (sprint-22 sweep quality)
  - Location: `carat/use_cases/discovery/follow_palette.rb:274`
  - Why: duplication: char_count re-implements the UTF-8 character count of a byte prefix that Domain::Utf8 should own (also open-coded in json_rpc_language_gateway.rb:1175 and visit_target.rb:210)
  - Fix: a Utf8 module function used by all three

  ### A query wider than its float is cut, not scrolled
  - Location: carat/use_cases/discovery/follow_palette.rb (query_row), carat/plugins/finder/plugin.rb (refresh), carat/adapters/frame_presenter.rb (place_cursor)
  - Why: the query row shows the start of the text and the cursor stays on the float's last cell, so the tail of a long query is not visible; the command line scrolled nothing either, but it was a screen wide.
  - Fix: show the tail of the text that fits before the cursor, with the leading cut marked, in the palette and the finder, and place the cursor at the cut text's end.
  - Also: carat/plugins/finder/plugin.rb, carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-23

  ### char_count, a UTF-8 character count of a byte prefix, is at carat/use_cases/discovery/follow_palette.rb:290 (sprint-32 sweep quality, note 20)
  - Location: carat/use_cases/discovery/follow_palette.rb:290
  - Why: char_count, a UTF-8 character count of a byte prefix, is a text helper inside a use case beside Utf8, and pad (follow_palette.rb:314) is DisplayWidth.fit with a cut mark
  - Fix: move char_count to Domain::Utf8 and pad to a DisplayWidth method taking the mark, so the key hints and other floats can share them
  - Category: quality

  From docs/backlog/carat/use_cases/discovery/show_key_hints.rb.md (4):

  ## The key hints keep two column guards that disagree (float-placement, quality advisory)

  - Where: `carat/use_cases/discovery/show_key_hints.rb:125`.
  - Why it matters: duplication: the state.screen_cols < 6 guard and the new limit < 1 check express one rule, and the old one now disagrees with text_room (it refuses a 5-column none screen whose limit is 1, and only limit < 1 protects rounded at 6).
  - Fix outline: drop state.screen_cols < 6 from line 125 and keep return if limit < 1 as the single column guard.
  - Category: editor
  - Added: 2026-11-14

  ## menu-hints quality advisory at carat/use_cases/discovery/show_key_hints.rb:112

  Location: `carat/use_cases/discovery/show_key_hints.rb:112`. Why: `segment` passes the empty literal `heads = []` to `collect_heads`, which appends Strings to it, the open pitfall of `docs/spinel-notes.md` where an empty literal is typed `Array[Integer]` and a callee's appends may be dropped. Fix outline: have `collect_heads` return the array it fills and the caller assign the result, as `Config#merge_runs` does.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-14

  ## menu-hints quality advisory at carat/use_cases/discovery/show_key_hints.rb:131

  Location: `carat/use_cases/discovery/show_key_hints.rb:131`. Why: a prefix of plugin actions (`plugin.NAME.ACTION`) always reads `plugin`, even for one plugin's actions, which names the mechanism and not what the keys do. Fix outline: for a plugin action take the segment after `plugin.`, or state the choice in the key-hints spec.
  - Category: editor
  - Added: 2026-11-14

  ### The hints read only the editor keymap (sprint-20 sweep quality, show_key_hints.rb:63)

  - Location: `carat/use_cases/discovery/show_key_hints.rb:63`
  - Why: the hints read only the editor keymap (@keymap.node_at), while HandleKey#lookup (handle_key.rb:213) answers first from a scratch buffer's own keymap, so a prefix the buffer's keymap binds shows no hints or the editor keymap's children for the same keys
  - Fix: look the node up in state.buffer.keymap first when it holds the prefix, as lookup does, with an editor_key_hints row for a scratch-buffer prefix
  - Category: editor
  - Added: 2026-11-19

  From docs/queue-backlog.md, Pool item 9, its `sweep-bugs` part (follow_palette.rb:212, sweep 15, this task's, its last part; repeat_last.rb:49, file_command_handler.rb:110, and walk_jumps.rb:49 are in docs/sprints/sprint.20261204T221834Z.md and operate.rb:212 in docs/sprints/sprint.20261204T215000Z.md; it leaves the line, whose whole text is in task 12's Entry)

  From docs/queue-backlog.md, Pool item 8, its `domain-tidy` sweep note 20 (char_count, this task's; the line whole is in task 10's Entry)

## Task 15: The plugin host requests' backlog, windows, UI, and the plugin link, is triaged and its live entries fixed

- Source: 3 backlog files, 21 entries: docs/backlog/carat/use_cases/plugins/window_requests.rb.md (17); docs/backlog/carat/use_cases/plugins/ui_requests.rb.md (3); docs/backlog/carat/use_cases/plugins/plugin_link.rb.md (1); docs/queue-backlog.md Pool item 8's `use-case-dups` notes 68 and 69 (its line in task 10)
- Heading: ## WindowRequests#in_window keeps a dead local and an unobservable restore; ## move_float bypasses the float use cases; ## The side string is mapped by a nested ternary and dispatched in four places; ## The window requests comments are stale since the slots change; ## WindowRequests#float_frame takes a name it never reads (float-placement, quality advisory); ## A plugin's tab page switch skips TabList#visit (sprint-2 review); ### Plugin host code repeats itself and breaks two record rules; ### The E36 branch of open_file_window has no test; ### open_file_window repeats SplitWindow with another minimum width (sprint-13 quality); ### close_scratch's E36 refusal has no test (sprint-13 quality); ### The host's open_as_tab fallback with no file window is reached by no shipped caller; ### Two plugin requests copy the keymap error loop (sprint-24 sweep quality); ### own_float_tab repeats float_in's lookup (floats.at(floats.index_of(window_or_current(id)))) at carat/use_cases/plugins/window_requests.rb:379 (sprint-26 sweep quality, note 53); ### own_float_tab repeats float_in's lookup at carat/use_cases/plugins/window_requests.rb:378 (sprint-28 sweep quality, note 37); ### duplication: own_float_tab repeats float_in's lookup (floats.at(floats.index_of(target))) and window_or_current, and float_in at carat/use_cases/plugins/window_requests.rb:398 (sprint-32 sweep quality, note 68); ### in_window, and open_in_split's hand-rolled copy at 204-212, put the tab at carat/use_cases/plugins/window_requests.rb:500 (sprint-32 sweep quality, note 69); ## Plugin host requests answer shared strings and stale comments; ## Plugin keymap errors are recorded by two copies of one loop; ### and carat/use_cases/plugins/ui_requests.rb:83 duplicate building a plugin keymap from lines at carat/use_cases/plugins/window_requests.rb:101 (sprint-26 sweep quality, note 33); ## PluginLink#float_frame's refusal branch is untested (float-placement, quality advisory); ## Small surface and wording tidy of the sweep (sprint-14 sweep quality)
- Where: carat/use_cases/plugins/window_requests.rb:1 to :576 (576 lines at f2b7a94), its entries citing :95, :101, :132, :145, :179, :214, :260, :283, :287, :293, :304, :319, :321, :344, :378, :379, :398, :500 as of their writing; carat/use_cases/plugins/ui_requests.rb:1 to :156 (156 lines at f2b7a94), its entries citing :78, :83, :84 as of their writing; carat/use_cases/plugins/plugin_link.rb:1 to :547 (547 lines at f2b7a94), its entries citing :276 as of their writing
- Accepted when: each of the 21 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a use_cases_plugins or use_cases_plugin_floats row (make test-one T=test/NAME.rb), or a test file of its own, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from these 3 backlog files (21):
  From docs/backlog/carat/use_cases/plugins/window_requests.rb.md (17):

  ## WindowRequests#in_window keeps a dead local and an unobservable restore

  - Where: `in_window` in `carat/use_cases/plugins/window_requests.rb` lines 293 and 304 at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: it assigns `state = @state` and never reads it (the block captures `open_file`'s own state), and it restores the float focus although its only caller, `open_file`, then calls `focus_at`, whose `TabPage#focus` leaves the float again, so the restore is never observable.
  - Fix outline: delete the dead line, and drop `saved_float` and its `enter`, or document that `in_window` keeps the focus for callers that do not refocus. Queued in `float-placement` with the other `floating-windows` notes.
  - Category: plugins
  - Added: 2026-11-07

  ## move_float bypasses the float use cases

  - Where: `WindowRequests#move_float` in `carat/use_cases/plugins/window_requests.rb` (line 247 at 803fe6e). Periodic quality advisory.
  - Why it matters: `open_float` and `close_float` go through `OpenFloat` and `CloseFloat` as section 5.3 asks of request families, while `move_float` writes the tab page's `FloatLayer` directly and ignores the result of `move`.
  - Fix outline: a `MoveFloat` use case beside the other two, or a class comment saying a move is a domain write needing none, with `FloatLayer#move` made void. Queued in `float-placement`.
  - Category: plugins
  - Added: 2026-11-07

  ## The side string is mapped by a nested ternary and dispatched in four places

  - Where: `carat/use_cases/plugins/window_requests.rb` lines 319 to 321, and the side dispatch in `TabPage#slot`, `TabPage#slot_at`, `Options#slot_size`, and `ToggleSlot#name_of`, at edaf2c2. Quality advisories in `layout-slots`, raised twice.
  - Why it matters: the nested ternary is harder to read than the `if`/`elsif` of `TabPage#slot`, and four copies of the side dispatch drift when a slot is added.
  - Fix outline: map the side once with a `case` or a small lookup and keep the per-side dispatch in `TabPage`.
  - Category: plugins
  - Added: 2026-11-09

  ## The window requests comments are stale since the slots change

  - Where: `open_file` in `carat/use_cases/plugins/window_requests.rb` line 145 and the class comment, lines 24 to 32, at 5e4c140. Periodic quality. Queue item `slots-tidy`.
  - Why it matters: `unfix_size` at line 162 also drops a bottom panel's fixed height, and scratch buffers no longer open only in side windows.
  - Fix outline: say the slot window loses its fixed size and rewrap the class comment.
  - Category: plugins
  - Added: 2026-11-09

  ## WindowRequests#float_frame takes a name it never reads (float-placement, quality advisory)

  - Where: `carat/use_cases/plugins/window_requests.rb:260`.
  - Why it matters: dead parameter: float_frame takes name and never reads it.
  - Fix outline: drop it from WindowRequests#float_frame and its PluginLink call, or say in the comment that it keeps the request family's shape.
  - Category: plugins
  - Added: 2026-11-14

  ## A plugin's tab page switch skips TabList#visit (sprint-2 review)

  - Where: `carat/use_cases/plugins/window_requests.rb:132` (the float branch of focus_window) and `focus_at` at line 281 (focus_window, open_file, open_in_split) assign the tab index directly. Sprint-2 review at 8b9bf6a.
  - Why it matters: the last tab page is not updated, so `g<Tab>` goes to the wrong tab page after the finder or explorer focuses a window in another tab page, unlike Vim.
  - Fix outline: switch through `TabList#visit`, with a row where a plugin focuses a window in another tab page and `g<Tab>` returns. Pool item `definitions-tidy`.
  - Category: plugins
  - Added: 2026-11-14

  ### Plugin host code repeats itself and breaks two record rules

  - Location: carat/use_cases/plugins/window_requests.rb:95 with ui_requests.rb:82 (binding errors loop), window_requests.rb:179 (split save and restore beside in_window at :303), buffer_requests.rb:144 with window_requests.rb:344, :347 (cursor_on), plugin_events.rb:205 (detail uncopied), pending_event.rb:9 (Struct never mutated), plugin_registry.rb:175 (recomputes cause), ui_requests.rb:123 and 4 more files (`e` for an entry), carat/plugins/explorer/plugin.rb:194, :331, :404, :422 and :160 (cursor_to and toggle) (sprint-8 sweep, quality); queued in `plugin-host-tidy`.
  - Why: duplicated helpers, a string crossing the plugin boundary uncopied, a Data value written as a Struct, and an unclear abbreviation.
  - Fix: one record_bindings, splits through in_window, one cursor helper, `detail.dup`, a Data subclass, `= cause`, `entry`, and a private cursor_to with toggle calling focus.
  - Also: carat/plugins/explorer/plugin.rb
  - Category: plugins
  - Added: 2026-11-16

  ### The E36 branch of open_file_window has no test

  - Location: carat/use_cases/plugins/window_requests.rb:287
  - Why: the branch that returns E36 for `close_scratch` on the editor's last window, replacing the old E444, is never exercised, so its message and the state it leaves are unproven (missing test).
  - Fix: add a row closing a lone scratch window with no room for a split, or drop the branch if it cannot happen.
  - Category: plugins
  - Added: 2026-11-17

  ### open_file_window repeats SplitWindow with another minimum width (sprint-13 quality)
  - Location: carat/use_cases/plugins/window_requests.rb:283, :291; carat/use_cases/windows/split_window.rb:36; plugin_registry.rb:360.
  - Why: it repeats floats.leave, layout.split, E36, adopt, focus, load, passing a minimum width of 1 where SplitWindow passes gutter width + 1, while the registry handles the same last-plugin-window case with an in-place show and unfix_size: two ways to do one thing; file_at(1) restates first_file.
  - Fix: one shared path for both cases, and first_file. Queue item `windows-buffers-walk`.
  - Also: carat/use_cases/windows/split_window.rb
  - Category: plugins
  - Added: 2026-11-17

  ### close_scratch's E36 refusal has no test (sprint-13 quality)
  - Location: carat/use_cases/plugins/window_requests.rb:287.
  - Why: closing a lone scratch window with no room for the file window answers E36 untested, unlike the other close_scratch scenarios (test/editor_plugins.rb, test/editor_explorer.rb).
  - Fix: a row closing a lone tree in a window too small to split, expecting E36. Queue item `windows-buffers-walk`.
  - Also: test/editor_plugins.rb, test/editor_explorer.rb
  - Category: plugins
  - Added: 2026-11-17

  ### The host's open_as_tab fallback with no file window is reached by no shipped caller
  - Location: carat/use_cases/plugins/window_requests.rb:214, docs/plugins.md:79
  - Why: every shipped plugin now checks editing_window before open_as_tab, so the host's no-file-window fallback to a tab page is dead for shipped callers, and docs/plugins.md asks each plugin to repeat the check
  - Fix: at the next plugin API minor step make open_as_tab with no file window open in the current window as open_file does, and drop the finder's own check
  - Also: docs/plugins.md
  - Category: plugins
  - Added: 2026-11-18

  ### Two plugin requests copy the keymap error loop (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/window_requests.rb:101`, `carat/use_cases/plugins/ui_requests.rb:83`
  - Why: open_scratch and live_prompt repeat the loop recording each binding error.
  - Fix: one `PluginRegistry#record_bindings(name, keymap)`.
  - Also: carat/use_cases/plugins/ui_requests.rb
  - Category: plugins
  - Added: 2026-11-21

  ### own_float_tab repeats float_in's lookup (floats.at(floats.index_of(window_or_current(id)))) at carat/use_cases/plugins/window_requests.rb:379 (sprint-26 sweep quality, note 53)

  - Location: carat/use_cases/plugins/window_requests.rb:379
  - Why: own_float_tab repeats float_in's lookup (floats.at(floats.index_of(window_or_current(id))))
  - Fix: return float_in(index, id).window.buffer.owner == name ? index : -1
  - Category: plugins
  - Added: 2026-11-22

  ### own_float_tab repeats float_in's lookup at carat/use_cases/plugins/window_requests.rb:378 (sprint-28 sweep quality, note 37)

  - Location: carat/use_cases/plugins/window_requests.rb:378, :396
  - Why: two copies of one lookup.
  - Fix: return float_in(index, id).window.buffer.owner == name ? index : -1.
  - Category: plugins
  - Added: 2026-11-22

  ### duplication: own_float_tab repeats float_in's lookup (floats.at(floats.index_of(target))) and window_or_current, and float_in at carat/use_cases/plugins/window_requests.rb:398 (sprint-32 sweep quality, note 68)
  - Location: carat/use_cases/plugins/window_requests.rb:398
  - Why: duplication: own_float_tab repeats float_in's lookup (floats.at(floats.index_of(target))) and window_or_current, and float_in then repeats it for every caller after own_float_tab or unlisted_float_tab
  - Fix: have own_float_tab call float_in(index, id) once the tab index is known
  - Category: quality

  ### in_window, and open_in_split's hand-rolled copy at 204-212, put the tab at carat/use_cases/plugins/window_requests.rb:500 (sprint-32 sweep quality, note 69)
  - Location: carat/use_cases/plugins/window_requests.rb:500
  - Why: in_window, and open_in_split's hand-rolled copy at 204-212, put the tab page, current window, and float focus back only on a normal return, with no ensure, so an open that raises inside a guarded plugin call leaves the editor focused on the borrowed window
  - Fix: restore in an ensure and have open_in_split use in_window
  - Category: quality

  ## Small surface and wording tidy of the sweep (sprint-14 sweep quality)

  - Where: the class comment of `carat/use_cases/plugins/window_requests.rb` (lines 24 to 32 at the sprint-14 sweep), mis-wrapped; one part of the sprint-14 sweep's quality entry, whose other parts are in the backlogs of the frame presenter, the process runner, and the file requests.
  - Why it matters: the one-word line "Windows" in the middle of a sentence reads as a broken paragraph.
  - Fix outline: rewrap the class comment. Queued in `plugin-host-tidy`; the entry above on the same comment (stale since the slots change) is fixed by the same edit.
  - Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open, the class comment still breaks after the word Windows; the entry moved here from the keymap backlog, since the file is the one the rewrap changes.
  - Category: editor
  - Added: 2026-11-17

  From docs/backlog/carat/use_cases/plugins/ui_requests.rb.md (3):

  ## Plugin host requests answer shared strings and stale comments

  - Where: `carat/use_cases/plugins/ui_requests.rb` line 78 (`icon` answers the shared glyph) and 107 (`run_ex` answers the message uncopied); `window_requests.rb` line 90 (`open_scratch` keeps the plugin's title string); unused requires in `carat/adapters/status_bar.rb` line 1 and `plugin_syntax.rb` line 1, `plugin_events.rb` line 6 requires `buffer_feed` for `BufferNotice`; stale comments at `carat/adapters/sgr_table.rb` line 8, `plugin_syntax.rb` line 69, `ui_requests.rb` line 81; `plugin_registry.rb` line 175 repeats `cause`; `plugin_events.rb` line 142 queues a resize no plugin wants. Periodic quality at 8d8832f, queued in item 37.
  - Why it matters: CLAUDE.md copies strings both ways at the plugin API, so a plugin appending to an answer changes the editor's icons or a buffer title.
  - Fix outline: copy each answered and stored string, with rows; fix the requires and comments; return early when no plugin wants the event.
  - Also: carat/adapters/status_bar.rb, carat/adapters/sgr_table.rb, CLAUDE.md
  - Category: plugins
  - Added: 2026-11-10

  ## Plugin keymap errors are recorded by two copies of one loop

  - Where: `carat/use_cases/plugins/ui_requests.rb` line 84 and `WindowRequests#open_scratch` in `carat/use_cases/plugins/window_requests.rb` line 94, each recording a keymap error as `plugin NAME: binding ERROR`. Quality review of `file-finder`.
  - Why it matters: a change to the message or the parsing has to be made twice.
  - Fix outline: one shared helper, for example on `PluginRegistry`, that builds a plugin's keymap from its lines and records the errors, called from both.
  - Also: carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-10

  ### and carat/use_cases/plugins/ui_requests.rb:83 duplicate building a plugin keymap from lines at carat/use_cases/plugins/window_requests.rb:101 (sprint-26 sweep quality, note 33)

  - Location: carat/use_cases/plugins/window_requests.rb:101
  - Why: and carat/use_cases/plugins/ui_requests.rb:83 duplicate building a plugin keymap from lines and recording each error; open_scratch passes the plugin's bindings uncopied while live_prompt copies them through Boundary.copied_lines, against the strings-copied rule
  - Fix: one helper (for example PluginRegistry#keymap_for(name, lines)) that copies, builds, and records, used by both
  - Also: carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-22

  From docs/backlog/carat/use_cases/plugins/plugin_link.rb.md (1):

  ## PluginLink#float_frame's refusal branch is untested (float-placement, quality advisory)

  - Where: `carat/use_cases/plugins/plugin_link.rb:276`.
  - Why it matters: tests beside behavior: the refusal branch (a disabled plugin answering FloatFrame.failure) is untested; `test/editor_floats.rb` calls WindowRequests#float_frame directly.
  - Fix outline: add an assertion through the link for an enabled and a disabled plugin.
  - Also: test/editor_floats.rb
  - Category: plugins
  - Added: 2026-11-14

  From docs/queue-backlog.md, Pool item 8, its `use-case-dups` sweep notes 68 and 69 (own_float_tab and in_window, this task's; the line whole is in task 10's Entry)

## Task 16: The default config's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 3 entries: docs/backlog/config/default.caratrc.md (3)
- Heading: ## Visual star and hash search the word, not the selection; ### The key-hint menu names its entries three ways; ### docs currency: the Options comment lists theme and background at config/default.caratrc:11 (sprint-26 review quality, note 4)
- Where: config/default.caratrc:1 to :880 (880 lines at f2b7a94), its entries citing :11, :200 as of their writing
- Accepted when: each of the 3 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a config_sync, domain_options_config, or editor_key_hints row (make test-one T=test/NAME.rb), make gen-config's output differing only where the entry says, made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (3):
  From docs/backlog/config/default.caratrc.md (3):

  ## Visual star and hash search the word, not the selection

  - Where: the `keymap.visual *` and `keymap.visual "#"` lines of `config/default.caratrc` (line 213), bound to `search.word_forward` and `search.word_backward`. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88.
  - Why it matters: Neovim's default visual `*` and `#` search the selected text, so a user selecting part of a line gets a different search than in Neovim, and the Search rows of `docs/compatibility.md` do not say so.
  - Fix outline: list the difference under Search in `docs/compatibility.md` now, and bind the visual keys to a selection search when one is added. Queued in `search-tidy`.
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-04

  ### The key-hint menu names its entries three ways

  - Location: `config/default.caratrc:200` to `:205` (the group names), the action descriptions shown for single keys (the explorer's toggle in `carat/plugins/explorer/plugin.rb`), `carat/domain/key_hints.rb`.
  - Why: under `<Space>` entries read as a long sentence (`Open the file tree, focus it, or close it when it is focused`), lowercase group names (`files`, `windows`), and title case (`Command palette`), in an order neither alphabetical nor the configuration's (ux-pass review finding 7). Reproduction: start on a file, `<Space>`, wait one second, `openspec/changes/archive/*-ux-pass/screens/msg-leader-menu.txt`.
  - Fix: a short sentence-case label for every entry, groups included (a hint label beside the long description), sorted by key.
  - Also: carat/plugins/explorer/plugin.rb, carat/domain/key_hints.rb
  - Category: editor
  - Added: 2026-11-15

  ### docs currency: the Options comment lists theme and background at config/default.caratrc:11 (sprint-26 review quality, note 4)

  - Location: config/default.caratrc:11
  - Why: docs currency: the Options comment lists theme and background among the options read from these lines only that :set does not change, but set-options and colorscheme-command made :set theme=, :set bg=, and :colorscheme change them live (SetCommandHandler NAMES and its header comment); the generated mirror carat/domain/default_config.rb:16 and docs/compatibility.md:699 (every one of them but theme, background, ... is set by :set too) carry the same stale text
  - Fix: take theme and background out of the read-from-these-lines-only list in config/default.caratrc and out of the exception list in docs/compatibility.md:699, then run make gen-config
  - Also: carat/domain/default_config.rb, docs/compatibility.md
  - Category: editor
  - Added: 2026-11-22

## Task 17: The fake terminal double's backlog is triaged and its live entry fixed

- Source: 1 backlog file, 1 entry: docs/backlog/carat/doubles/fake_terminal.rb.md (1)
- Heading: ## FakeTerminal#input? is called by no test
- Where: carat/doubles/fake_terminal.rb:1 to :117 (117 lines at f2b7a94)
- Accepted when: each of the 1 entry is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a row of the test that reads the double, or a test/lint.rb row when the method goes (make test-one T=test/NAME.rb), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (1):
  From docs/backlog/carat/doubles/fake_terminal.rb.md (1):

  ## FakeTerminal#input? is called by no test

  - Where: `FakeTerminal#input?` in `carat/doubles/fake_terminal.rb` (line 55 at 5b128b5). Periodic quality at 5b128b5.
  - Why it matters: dead code in a double a reader must check before trusting what the tests exercise.
  - Fix outline: delete it.
  - Category: editor
  - Added: 2026-11-05

## Task 18: The compatibility table's backlog is triaged and its live entries fixed

- Source: 1 backlog file, 16 entries: docs/backlog/docs/compatibility.md.md (16)
- Heading: ## The :noh row names a test that has no :noh case; ## The float behavior of the close and focus commands has no compatibility row; ## The diagnostics display is missing from the compatibility table and the architecture; ## The mouse is not supported; ## The docs deny or omit the winbar; ## The finder's normal-mode Ctrl-P differs from Neovim unsaid; ## The indent-guides docs claim an untested start screen and reword untouched sentences; ### Quality: the winbar row of the compatibility table names the old separator, docs/compatibility.md:587; ### The core Branch slot row of docs/compatibility.md contradicts the git_signs segment; ### vim-line-commands-b's quality advisories reached main unrecorded; ### The finder's <C-t> row leaves out the lone-tree case; ### The :p row gives its bang refusal as a bare E477; ### The compatibility row misstates Neovim's sign column width; ## Completion docs advisories; ## The README's parameter-info sentence splits a paragraph; ### Quality advisory: README says finder boxes share an edge under every border (README.md:58)
- Where: docs/compatibility.md:1 to :837 (837 lines at f2b7a94), its entries citing :1, :332, :441, :466, :528, :537, :541, :587 as of their writing; docs/queue-backlog.md's `design-drift-sync` (docs/compatibility.md:527 and docs/design.md sections 3 and 7) is a user request, no backlog entry, and stays in the queue; a compatibility row that a fix of tasks 1 to 17 changes is that task's to write, so this task comes last; tools/readme_rewrite_test.sh's backlog-moved group reads three of these entries here now
- Accepted when: each of the 16 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/docs_lint.sh row in tools/tools_test.sh, a test/lint.rb docs rule row, or the code test the row names (make test-one T=test/NAME.rb, or the tools test), made to fail first against the code it checks, a security entry before the others; an entry that duplicates another closed as its duplicate, citing the one fixed; a live entry whose fix needs a look docs/design.md does not state (a new colour, glyph, icon, or motion) recorded whole in docs/sprints/deferred.md instead of fixed; `make stages` passes
- Entry: the backlog entries, whole, from this backlog file (16):
  From docs/backlog/docs/compatibility.md.md (16):

  ## The :noh row names a test that has no :noh case

  - Where: the `:noh[lsearch]` row of `docs/compatibility.md` (line 262), and task 3.2 of the archived `buffer-search` change, which say `use_cases_ex` proves `:set` and `:noh`; `test/use_cases_ex.rb` has no `:noh` or search-option case. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88.
  - Why it matters: the compatibility table is how a reader finds the test of a command, and this one points to a file that does not test it (`editor_search` does).
  - Fix outline: drop `use_cases_ex` from the row, or add the `:noh` and search-option cases to `test/use_cases_ex.rb`. Queued in `search-tidy`.
  - Also: test/use_cases_ex.rb
  - Category: design
  - Added: 2026-11-04

  ## The float behavior of the close and focus commands has no compatibility row

  - Where: `docs/compatibility.md`, for `:q`, `:close`, Ctrl-W c, the Ctrl-W focus commands, and normal-mode Esc in a float, at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: in a float these close or leave only the float, and Esc closing floats is not Neovim's behavior, but no row records either, so the difference is invisible to a reader of the table.
  - Fix outline: add rows naming `test/editor_floats.rb` for each, marking Esc as a difference from Neovim.
  - Also: test/editor_floats.rb
  - Category: design
  - Added: 2026-11-07

  ## The diagnostics display is missing from the compatibility table and the architecture

  - Where: the `:LspStart` row of `docs/compatibility.md` (line 278 at fb09c6b) and `docs/architecture.md` (line 260). Periodic quality at fb09c6b.
  - Why it matters: the row omits that a start after a crash clears the drawn diagnostics (the language-server spec and the `editor_lsp` test 'diagnostics after a crash and a start' require it); no row describes the diagnostic signs over a plugin's sign or the cursor line's message in normal mode, though the `diagnostics-display` pull request says the table documents the display; the architecture still says the gateway returns `Diagnostic` values where `diagnostics(path)` returns a `DiagnosticList`.
  - Fix outline: add the clearing to the `:LspStart` row, rows for the signs and the message row with their tests, and name `DiagnosticList` at the architecture line. Queued in `diagnostics-tidy`.
  - Also: docs/architecture.md
  - Category: design
  - Added: 2026-11-07

  ## The mouse is not supported

  - Where: the terminal driver and the key decoder; roadmap UI item `mouse`, moved here from `docs/queue.md` by the user's decision at `breadcrumbs`.
  - Why it matters: not needed yet; carat never enables mouse reporting, so leaving it out breaks nothing. When it is done, three known risks: Shift-drag must still select text in the terminal, the reporting mode must be restored on every exit path (quit, crash, suspend, a raising plugin), and mouse sequences must be decoded so they never reach the keymap as typed keys.
  - Fix outline: clicks, drags, and the wheel acting on windows, bars, and floats as in Neovim, each with a `docs/compatibility.md` row, with a case per exit path restoring the mode, a decoder case that no mouse sequence reaches the keymap, and a key costing nothing more. Not queued until the user asks.
  - Category: design
  - Added: 2026-11-09

  ## The docs deny or omit the winbar

  - Where: `docs/compatibility.md` line 441 (Bars says no winbar, against Breadcrumbs at line 518); `docs/architecture.md` line 257 (the FramePresenter bullet omits the winbar row and its painter), at 7711421. Periodic quality. Queue items `docs-index` and `architecture-drift`.
  - Why it matters: two documents contradict the delivered feature.
  - Fix outline: drop the denial or point to Breadcrumbs; name the winbar and `Winbar` in the bullet.
  - Also: docs/architecture.md
  - Category: design
  - Added: 2026-11-09

  ## The finder's normal-mode Ctrl-P differs from Neovim unsaid

  - Where: the File finder section of `docs/compatibility.md` (line 493). Quality review of `file-finder`.
  - Why it matters: normal-mode `<C-p>` moves the cursor up a line in Neovim; the finder takes it without saying so.
  - Fix outline: note the difference in the section, removable with `keymap.normal <C-p> none`.
  - Category: design
  - Added: 2026-11-10

  ## The indent-guides docs claim an untested start screen and reword untouched sentences

  - Where, at 6cb3c55: the Windows row of `docs/compatibility.md` line 537, which credits `adapters_indent_guides` with the start screen showing no guide though no case draws the start screen; `docs/architecture.md` lines 113 and 257, which reword sentences the change does not touch (the Nerd Font glyph clause, reading the state, the two preallocated frames). Quality advisories in `indent-guides`.
  - Why it matters: a compatibility row naming a test that does not prove it hides a gap, and rewording unrelated sentences widens a change's scope and its review.
  - Fix outline: add a start-screen case to the guides table or drop the start screen from the row's claim; restore the untouched wording and keep only the additions that name `indentguides`, `IndentGuides`, and the guides in the row record.
  - Also: docs/architecture.md
  - Category: design
  - Added: 2026-11-10

  ### Quality: the winbar row of the compatibility table names the old separator, docs/compatibility.md:587

  - Why: docs currency; the winbar row still says the symbols are joined by ` > `, while the winbar now joins them with ` › `.
  - Fix: say ` › `, and ` > ` under `option.icons ascii`.
  - Category: design
  - Added: 2026-11-14

  ### The core Branch slot row of docs/compatibility.md contradicts the git_signs segment

  - Location: carat/domain/status_slots.rb:18, carat/adapters/status_bar.rb:164 and :241, docs/compatibility.md:466 and :468 (sprint-9 review, quality); queued in `ui-code-tidy` beside "## The status bar's branch slot has no writer".
  - Why it matters: only tests fill the core branch slot while git_signs draws the branch as its own segment at the same priority 40, yet the compatibility row says the core slot shows it.
  - Fix outline: remove the slot from StatusSlots and StatusBar and fold the row into the git_signs row, or have the plugin fill the core slot.
  - Also: carat/domain/status_slots.rb, carat/adapters/status_bar.rb
  - Category: design
  - Added: 2026-11-16

  ### vim-line-commands-b's quality advisories reached main unrecorded
  - Location: `docs/compatibility.md:332` (the Substitute section's opening sentence pasted inside itself), `carat/domain/ex_range.rb:151` (`.5`, `$ 1`, `. 5` answer E16 where Neovim reads an implicit offset, untested), `carat/domain/ex_range.rb:101` (resolve re-reads the error text against UNREAD), `docs/codebase-map.md:128` (Messages entry lacks E477 and REPORT; RegisterCount lacks parse_count).
  - Why: the package step fixed 2, the push gate refused, it reverted them (653eefe) and appended 1 of 4 to docs/findings (vim-line-commands-b retro note 5).
  - Fix: rewrite the sentence as one; treat an address base followed by digits or blanks as unread, with a `domain_ex_range` row for `.5d`; call `unread?` directly; name the 3 symbols in the map. Skip any part already folded from the vim-line-commands-b findings file.
  - Also: carat/domain/ex_range.rb, docs/codebase-map.md
  - Category: design
  - Added: 2026-11-18

  ### The finder's <C-t> row leaves out the lone-tree case
  - Location: docs/compatibility.md:528
  - Why: the explorer's row (line 508) and the file-finder spec state that with no file window the tab open opens as <CR> does, but the finder's <C-t> row omits it, so the table under-describes the behavior
  - Fix: append "and with no file window as <CR> opens" to the row
  - Category: design
  - Added: 2026-11-18

  ### The :p row gives its bang refusal as a bare E477
  - Location: docs/compatibility.md:1
  - Why: the :p row names its bang refusal as a bare E477 while its other errors and the :normal row give the full text.
  - Fix: write E477: No ! allowed.
  - Category: design
  - Added: 2026-11-18

  ### The compatibility row misstates Neovim's sign column width

  - Location: docs/compatibility.md:541
  - Why: it says Neovim draws signcolumn=yes:1 one cell where its default auto takes two, but Neovim reserves two cells per sign column for both yes:1 and auto (auto:1), as the proposal itself says.
  - Fix: write that the column is one cell where Neovim's sign column (yes:1 or the default auto) takes two.
  - Category: design
  - Added: 2026-11-19

  ## Completion docs advisories

  - Where: `docs/compatibility.md`, moved from `README.md` by `readme-rewrite`: `README.md` (line 63 at 334d899), where the raw-mode sentence explaining why Ctrl-S works moved to the end of the completion paragraph; the language-services area of `docs/codebase-map.md` (line 593) names only `test/domain_rpc_framer.rb` for `ControlText`, though `test/domain_fuzzy_match.rb` (line 267 of the map) also holds the `ControlText.plain`, `CompletionItem`, and `CompletionList` tables; the 5.3 bullet of `docs/architecture.md` (line 180) says these use cases answer an unavailable service with an empty response and a message, while completion with no ready source opens nothing and reports nothing. Quality advisories in `completion`.
  - Why it matters: the README sentence no longer follows the Ctrl-S sentence it explains, the map hides where the `ControlText.plain` table lives, and the architecture contradicts the completion spec (typing behaves as without completion).
  - Fix outline: put the raw-mode sentence back after "Ctrl-S saves ... stay in insert mode." and keep the completion paragraph on its own; name `test/domain_fuzzy_match.rb` for `ControlText.plain` in the language-services line or move those tables to a test named after them; say completion stays silent when its source is not ready, or state the `CompletionPort` route in the 5.1 completion bullet instead.
  - Also: docs/codebase-map.md, test/domain_rpc_framer.rb, test/domain_fuzzy_match.rb, docs/architecture.md
  - Category: design
  - Added: 2026-11-07

  ## The README's parameter-info sentence splits a paragraph

  - Where: `docs/compatibility.md`, moved from `README.md` by `readme-rewrite`: `README.md` line 64 at c1b3a12 (periodic quality). Queued in `docs-index`.
  - Why it matters: the sentence follows the raw-mode Ctrl-S note, separating it from the language-service description.
  - Fix outline: move it before the raw-mode sentence.
  - Category: design
  - Added: 2026-11-09

  ### Quality advisory: README says finder boxes share an edge under every border (README.md:58)

  - Location: `docs/compatibility.md`, moved from `README.md` by `readme-rewrite`: README.md:58
  - Why: docs currency; it says the finder's list and preview boxes share an edge, but under option.winborder none they stand two columns apart.
  - Fix: say they share an edge under a drawn border and keep a gap under none.
  - Category: design
  - Added: 2026-11-14

