# Sprint 20261203T220601Z

Decisions: the user's request of 2026-12-03 plans four sprints, one sprint file each, all four confirmed as written, no merge, no drop, delivered after the facet sprint (docs/sprints/sprint.20261202T093540Z.md) and the git sprint (docs/sprints/sprint.20261202T134859Z.md) in this order: security and guards (docs/sprints/sprint.20261203T220600Z.md), features (this file), deferred (docs/sprints/sprint.20261203T220602Z.md), containers (docs/sprints/sprint.20261203T220603Z.md); this sprint holds the three items of Sprint 33 of docs/queue-feature.md in their order (explorer-look, background-theme, finder-path-safe), one task each, the section drained and their backlog entries moved here whole; explorer-look's heading "### The current row's label is not bold" was already moved into the facet sprint's task 10 (one-accent) on 2026-12-03, which delivers first, so it is cited here, not moved twice, and explorer-look holds that row as one-accent leaves it; background-theme also takes the two later entries of the same open defect in docs/backlog/carat/drivers/ansi_terminal.rb.md (sprint-26 note 51 and sprint-30 note 77, the awaiting that never ends and the comment that says it does), so no copy of it stays behind; the deferred sprint's AnsiTerminal task (the injected clock and the key typed while a reply start is held) touches the same held reply after this sprint merges, the order keeping the two deliveries apart; finder-path-safe's finder headings (Grep.safe, the file finder's paths) are first checked at HEAD, where SafeText already serves both, and closed with their rows when they pass; the user's council items A, B, D to H stay out and the debugger items stay in the feature Pool.

## Task 1: The explorer opens 36 columns wide and its current row reads as the design says

- Source: docs/queue-feature.md, Sprint 33 item 1; docs/backlog/carat/domain/icons.rb.md, docs/backlog/carat/adapters/frame_presenter.rb.md
- Heading: `explorer-look`; "### The nerd set's current marker is still a chevron"; "### The current row's icon loses its file-type color"; cited, not moved: "### The current row's label is not bold" (in docs/sprints/sprint.20261202T093540Z.md, task 10)
- Where: carat/plugins/explorer/plugin.rb:66 (the `plugin.explorer.width 30` option line) and :517 (the width 30 fallback); config/default.caratrc:842 (`plugin.explorer.width 30`); carat/adapters/frame_presenter.rb:888 (paint_marked_row: the whole row in the selection group, the icon's DevIcon group lost); carat/domain/highlight.rb and carat/domain/themes.rb (a selection layer beside the cursor-line and sidebar layers); carat/domain/icons.rb:22 (the nerd `current`, U+F054, a chevron) and test/domain_icons.rb (every nerd glyph a private use code point); docs/design.md:136 (section 8, Editor and explorer: 36 columns)
- Accepted when: rows that fail before the fix: an editor_explorer row for the tree opening 36 columns wide with no width set, `plugin.explorer.width` still honoured; adapters_frame_presenter rows for the current row's icon keeping its DevIcon foreground over the selection background, its label bold (held as the facet sprint's one-accent leaves it), and, under `option.icons nerd`, the current row marked with a bar, not a chevron, test/domain_icons.rb's rule for `current` changed with the reason written beside it; each at truecolor, 16 colors, and NO_COLOR
- Entry: the whole queue line, Sprint 33 item 1 of docs/queue-feature.md: "1. `explorer-look` (T2 user request, estimated medium). Where: `carat/plugins/explorer/plugin.rb:66` and `:517` (width 30), `carat/adapters/frame_presenter.rb:888` paint_marked_row, `carat/domain/icons.rb:22` (nerd `current` U+F054). Why: `docs/design.md:136` sets 36 columns; the current row drops its icon's file-type color, its label is not bold, and the nerd set's marker is still a chevron (3 explorer-rows findings). Outcome: the tree opens 36 wide and its current row reads as design section 8 says. Accepted when an `editor_explorer` width row and `adapters_frame_presenter` rows for the icon group, the bold label, and the nerd bar fail before. Backlog: "### The nerd set's current marker is still a chevron", "### The current row's icon loses its file-type color", "### The current row's label is not bold"."
  The backlog entry, whole, from docs/backlog/carat/domain/icons.rb.md:
  ### The nerd set's current marker is still a chevron
  - Location: `carat/domain/icons.rb` (the nerd `current` glyph, U+F054)
  - Why: `docs/design.md` section 5 says no selected row takes a `>` or `›`, but `test/domain_icons.rb` requires every nerd glyph to be a private use code point, and `▎` is not one, so the nerd set keeps its chevron at the explorer's current row.
  - Fix: a private use glyph that is a left bar (or a decision that the nerd set's `current` may be `▎`, with the test's rule relaxed for that name).
  - Also: docs/design.md, test/domain_icons.rb
  - Category: editor
  - Added: 2026-11-24
  The backlog entry, whole, from docs/backlog/carat/adapters/frame_presenter.rb.md:
  ### The current row's icon loses its file-type color
  - Location: `carat/adapters/frame_presenter.rb` (`paint_marked_row`)
  - Why: the fill puts the whole row in `PmenuSel`, so the icon cell is drawn in the selection group, not its `DevIcon` group; a cell holds one group and no selection layer exists.
  - Fix: a selection layer beside the cursor-line and sidebar layers in `Highlight` and `Themes.from_palette`, so any group keeps its foreground over the selection background.
  - Category: editor
  - Added: 2026-11-24

## Task 2: The terminal's background reply is read within a bound and never reaches the keys

- Source: docs/queue-feature.md, Sprint 33 item 2; docs/backlog/carat/drivers/ansi_terminal.rb.md
- Heading: `background-theme`; "### An unanswered OSC 11 query keeps the terminal awaiting for the whole session (sprint-22 sweep quality)"; "### A late OSC 11 reply's tail is read as keys"; "### An OSC 11 answer split inside its introducer reaches the keys (sprint-22 sweep quality)"; with the same defect's "### a read that times out with no held reply at carat/drivers/ansi_terminal.rb:83 (sprint-26 sweep quality, note 51)" and "### the read_key comment says a timed-out read ends the at carat/drivers/ansi_terminal.rb:76 (sprint-30 sweep quality, note 77)"
- Where: carat/drivers/ansi_terminal.rb:88 (read_key: a nil read ends the awaiting only while a reply start is held), :78 to :87 (its comment), :32 (REPLY_SECONDS), :147 (timed_out?), :160 (take_reply: the INTRODUCER found only whole within one read), :176 (finish_reply); carat/domain/terminal_background.rb (QUERY, INTRODUCER, reply_size); test/drivers_ansi_terminal.rb
- Accepted when: test/drivers_ansi_terminal.rb rows that fail before the fix: a terminal that never answers stops being awaited within a bound (a time or a number of reads since the query), after which a key run starting with `ESC ]11;` reaches the keys whole; a late reply's tail arriving after the held start was dropped discarded up to its BEL or ESC backslash within one more short window, a key typed after that window kept; a reply split inside its introducer (a read ending in `ESC ]1`) held and taken out, none of its bytes reaching the keys; the read_key comment saying what the code does; the existing reply rows held
- Entry: the whole queue line, Sprint 33 item 2 of docs/queue-feature.md: "2. `background-theme` (T2 user request, estimated medium, pushed back 6, critical d carat/drivers/ansi_terminal.rb). Where: `carat/drivers/ansi_terminal.rb:79` read_key's OSC 11 reply. Why: an unanswered query keeps the reader awaiting the whole session, a late reply's tail and a reply split inside its introducer reach the keys as typed text. Outcome: the reply is read within a bound and never reaches the keys. Accepted when driver rows for an unanswered, a late, and a split reply fail before. Backlog: "### An unanswered OSC 11 query keeps the terminal awaiting for the whole session (sprint-22 sweep quality)", "### A late OSC 11 reply's tail is read as keys", "### An OSC 11 answer split inside its introducer reaches the keys (sprint-22 sweep quality)"."
  The backlog entry, whole, from docs/backlog/carat/drivers/ansi_terminal.rb.md:
  ### An unanswered OSC 11 query keeps the terminal awaiting for the whole session (sprint-22 sweep quality)

  - Location: `carat/drivers/ansi_terminal.rb:84`
  - Why: an OSC 11 query that is never answered leaves @awaiting true for the whole session, so every later read scans for the introducer and a key run that starts with it (pasted text, or Alt-] then 11;) is taken as an answer up to its terminator or LIMIT; the read_key comment says a timeout ends the awaiting, but it ends only while part of an answer is held
  - Fix: stop awaiting after a set time or number of reads since the query (the late-answer test kept inside that limit) and correct the comment
  - Also reported: sprint-22 sweep note 56 (ansi_terminal.rb:83)
  - Category: editor
  - Added: 2026-11-20
  - Merged: ### read_key awaits an OSC 11 answer for the whole session at carat/drivers/ansi_terminal.rb:79 (sprint-28 sweep quality, note 32)
  - Location: carat/drivers/ansi_terminal.rb:79
  - Why: a terminal that never answers leaves every later read scanned, so a later `ESC ]11;` in typed or pasted input is swallowed as an answer.
  - Fix: stop awaiting at the first empty timeout or a deadline, with a missing-answer test.
  The backlog entry, whole, from docs/backlog/carat/drivers/ansi_terminal.rb.md:
  ### A late OSC 11 reply's tail is read as keys
  - Location: carat/drivers/ansi_terminal.rb:78 (security Low, confidence 2)
  - Why: the rest of an OSC 11 reply that arrives after a read timeout is passed on as keys; those bytes are hex digits, slashes, and ESC backslash, which can run normal-mode commands such as r, f, b, or a search; they come from the terminal emulator, not an attacker, so this is a robustness issue, and the change only documents the existing behavior and adds a test for it.
  - Fix: after a timeout drops a held reply start, keep discarding until the next BEL or ESC backslash, but only for one more short read window, so keys typed later are not eaten.
  - Category: security
  - Added: 2026-11-20
  The backlog entry, whole, from docs/backlog/carat/drivers/ansi_terminal.rb.md:
  ### An OSC 11 answer split inside its introducer reaches the keys (sprint-22 sweep quality)

  - Location: `carat/drivers/ansi_terminal.rb:138`
  - Why: blocking: take_reply finds the OSC 11 answer only by a whole INTRODUCER inside one read, so an answer split inside its first five bytes (a read ending in "\\e]1") is not held and its bytes reach the key parser as keys (in Normal mode 1, 1, ;, r, g, b, : can replace a character and open the command line); test/drivers_ansi_terminal.rb tests splits only after the introducer
  - Fix: while awaiting, hold a trailing proper prefix of INTRODUCER at the end of a read for the next one, and add a row splitting the answer at "\\e]1"
  - Also: test/drivers_ansi_terminal.rb
  - Category: editor
  - Added: 2026-11-20
  The backlog entry, whole, from docs/backlog/carat/drivers/ansi_terminal.rb.md:
  ### a read that times out with no held reply at carat/drivers/ansi_terminal.rb:83 (sprint-26 sweep quality, note 51)

  - Location: carat/drivers/ansi_terminal.rb:83
  - Why: a read that times out with no held reply leaves @awaiting true, so against a terminal that never answers OSC 11 every read for the whole session still scans for and strips \e]11; from the keys (a paste or key sequence starting with it would be eaten as a reply)
  - Fix: end the awaiting at the first timeout or after a fixed bound of reads or seconds, with a driver test of a terminal that never answers
  - Category: editor
  - Added: 2026-11-22
  The backlog entry, whole, from docs/backlog/carat/drivers/ansi_terminal.rb.md:
  ### the read_key comment says a timed-out read ends the at carat/drivers/ansi_terminal.rb:76 (sprint-30 sweep quality, note 77)

  - Location: carat/drivers/ansi_terminal.rb:76
  - Why: the read_key comment says a timed-out read ends the awaiting, but the code ends it only when a start of an answer is held, so a terminal that never answers keeps the reads scanning for OSC 11 forever
  - Fix: state that in the comment, or end the awaiting after a bounded number of empty timeouts with a test
  - Category: editor
  - Added: 2026-11-23

## Task 3: Names outside buffer lines show format code points as markers, from one table

- Source: docs/queue-feature.md, Sprint 33 item 3; docs/backlog/carat/domain/frame.rb.md, docs/backlog/carat/domain/display_width.rb.md, docs/backlog/carat/plugins/finder/grep.rb.md, docs/backlog/carat/plugins/finder/plugin.rb.md
- Heading: `finder-path-safe`; "### Frame#put_from writes bidirectional and zero-width format code points raw (security Low (6))"; "### Names and menus still draw format code points raw"; "### Two tables of the format code points drift apart at carat/domain/display_width.rb:190 (sprint-32 review quality)"; "### Grep.safe passes bidi and zero-width format code points into rows"; "### The file finder shows paths as the file lists them"
- Where: carat/domain/frame.rb:181 (put_from, which maps control? and not format_char?), with DisplayWidth.text_width and bytes_within and the markdown text; the writers it serves: carat/adapters/tab_bar.rb (tab names), carat/adapters/status_bar.rb, carat/adapters/float_painter.rb (floats and menus); carat/domain/display_width.rb:190 (format_char?, U+2060 to U+206F) against carat/plugins/finder/safe_text.rb:71 (format_control?, U+2066 to U+2069 only); carat/plugins/finder/plugin.rb:520 and :597 (SafeText on the file finder's title and rows); carat/plugins/finder/grep.rb (rows through SafeText); carat/plugin_api.rb (where one table is offered to plugins)
- Accepted when: rows that fail before the fix: a domain_frame row writing a tab name holding U+202E, and one holding U+200B, stores the marker LinePainter draws, its width counted the same in text_width and bytes_within, with a row per writer (tab bar, status bar, a float, a menu); one table of the format code points, offered to plugins through carat/plugin_api.rb and read by DisplayWidth and SafeText, a row per range (U+200B to U+200F, U+202A to U+202E, U+2060 to U+2064, U+2066 to U+2069) in both; plugins_finder rows with U+202E in a grep row, a grep preview title, a file finder row, and its preview title confirmed blank, the two finder headings closed with those rows when they already pass at HEAD
- Entry: the whole queue line, Sprint 33 item 3 of docs/queue-feature.md: "3. `finder-path-safe` (T2 user request, security Low (6), estimated medium, pushed back 6, critical a carat/domain/frame.rb). Where: `carat/domain/frame.rb:181` put_from (tab names at `carat/adapters/tab_bar.rb:207`, the status bar, floats, menus); `carat/domain/display_width.rb:190` against `carat/plugins/finder/safe_text.rb:71`. Why: a project file named with U+202E reorders the tab row (sprint-32 Low (6)); two code point tables differ (U+2060 to U+2065). Outcome: names outside buffer lines show format code points as markers, widths matching; one table. Accepted when a frame test of a tab name holding U+202E fails before; finder rows with U+202E confirmed blank. Backlog: "### Frame#put_from writes bidirectional and zero-width format code points raw (security Low (6))", "### Names and menus still draw format code points raw", "### Two tables of the format code points drift apart at carat/domain/display_width.rb:190 (sprint-32 review quality)", "### Grep.safe passes bidi and zero-width format code points into rows", "### The file finder shows paths as the file lists them"."
  The backlog entry, whole, from docs/backlog/carat/domain/frame.rb.md:
  ### Frame#put_from writes bidirectional and zero-width format code points raw (security Low (6))

  - Where: `carat/domain/frame.rb:195`.
  - Why it matters: `DisplayWidth.of` gives them width 1, so they are not skipped; a buffer name, a file name in the tab or status bar, or LSP hover and float text holding U+202E can make the terminal reorder or hide the row, a visual spoofing of what the user sees outside buffer lines.
  - Fix outline: in `put_from`, map `DisplayWidth.format_char?(raw)` to `REPLACEMENT` (or the `<xxxx>` marker) beside `control?`, and count the same in `text_width`, `bytes_within`, and `markdown_text`, with a frame test for each writer.
  - Category: security
  - Added: 2026-11-24
  The backlog entry, whole, from docs/backlog/carat/domain/frame.rb.md:
  ### Names and menus still draw format code points raw
  - Location: `carat/domain/frame.rb` `put_from` (:195) and `DisplayWidth.text_width`, `bytes_within`, used by the tab bar, the status bar, floats, menus, and markdown text
  - Why: a buffer name, a symbol name, or a float line holding U+202E or U+200B is still stored in a cell as it is, so a terminal reorders or hides the row; only buffer-line text goes through `LinePainter` here
  - Fix: have `put_from` store U+FFFD (or the marker) for `format_char?` beside `control?`, and count the same in `text_width`, `bytes_within`, and `markdown_text`, with a frame test per writer
  - Category: editor
  - Added: 2026-11-24
  The backlog entry, whole, from docs/backlog/carat/domain/display_width.rb.md:
  ### Two tables of the format code points drift apart at carat/domain/display_width.rb:190 (sprint-32 review quality)
  - Location: carat/domain/display_width.rb:190 (format_char?, render-text-lows), carat/plugins/finder/safe_text.rb:71 (format_control?)
  - Why: the editor marks U+2060 to U+206F while the finder blanks only U+2066 to U+2069, and nothing keeps the two lists in step, so a word joiner or invisible operator is marked in file text but passes raw through the finder's rows.
  - Fix: one table offered to plugins through the plugin API that both read, with a test row per range.
  - Category: quality
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/grep.rb.md:
  ### Grep.safe passes bidi and zero-width format code points into rows
  - Location: carat/plugins/finder/grep.rb (Grep.safe, Grep.utf8_size, and the class comment wrap)
  - Why: U+202A to U+202E and U+2066 to U+2069 from untrusted files reach the rows, so a row can show another path or line; Grep.safe and Grep.utf8_size are public though used only inside Grep, and the class comment overruns the wrap. Not delivered by finder-grep-b.
  - Fix: replace those code points in Grep.safe, make Grep.safe and Grep.utf8_size private class methods, rewrap the class comment, with a test row per replaced code point.
  none
  - Category: plugins
  - Added: 2026-11-20
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/plugin.rb.md:
  ### The file finder shows paths as the file lists them
  - Location: carat/plugins/finder/plugin.rb, `list_lines` and the file finder's preview title in `refresh`
  - Why: the grep rows and the grep preview's title show a path through `Grep#safe`, but the file finder's rows and preview title show the listed path as it is, so a file name with a control byte or a bidirectional override reaches the terminal there.
  - Fix: pass the file finder's row text and preview title through the same safe-text path (make it a public `Finder` helper shared with `Grep`); accepted when a test lists a file named with a tab and an escape and shows spaces in the list and the title.
  - Category: plugins
  - Added: 2026-11-20
