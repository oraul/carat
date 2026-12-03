# Sprint 20261202T093540Z

Decisions: the user's request of 2026-12-02 puts every Facet design item, Pool item 6 of docs/queue-feature.md, into this one sprint, no split, one task per item in the user's order (dim-backdrop, float-polish, separator-styles, glyph-audit, plugin-ui-tokens, finder-refined, key-hints-dock, start-gem, diagnostic-text), so plugin-ui-tokens' disputed security Low (3) keeps its place fifth rather than going first; the backlog headings the queue folded into float-polish, plugin-ui-tokens, and finder-refined move with their items; the user's requests of 2026-12-03, after the async sprint merged (#350), update this sprint: explorer-git, its task 10, moves into the git sprint (docs/sprints/sprint.20261202T134859Z.md) after git-panel, reusing git-panel's hardened status reader on the async port; three tasks follow diagnostic-text in the user's order, one-accent (task 10, with the two backlog entries waiting on it), status-spinner (task 11, the braille frames the user chose, ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏, with an ascii fallback), and empty-states (task 12); every Where line reference is refreshed against main after the async merge; light-theme contrast (the light theme's BORDER and SEARCH colors) is queued as its own small item in docs/queue-feature.md, not in a sprint; council items A, B, D to H stay out until the user says yes; delivery order: docs/sprints/sprint.20261203T120216Z.md (architecture and map) first, then this sprint, then the git sprint.

## Task 1: Modal floats dim the screen behind them

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `dim-backdrop`
- Where: carat/adapters/float_painter.rb:246 (paint_floats draws a float over the cells behind it as they are); carat/domain/float_spec.rb:10 (a spec carries no modal mark); docs/design.md:16 (the Surfaces rule)
- Accepted when: an adapters_float_painter row with a modal float open (the finder, the palette, a pick list) drawing the window text behind it in the GUIDE tone, and a row with a non-modal float (completion, hover, hints, a notification) leaving that text in its own colors, fail before the fix; a NO_COLOR row keeps the text behind plain
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `dim-backdrop` (T2 user request, estimated medium). Its design, docs/design.md section 1: "Surfaces, back to front. The editor (BG); panels (row 0, sidebars, the bottom panel); the status bar and keycaps (PANEL); floats (FLOAT); and, behind a modal float, the dimmed backdrop. Modal floats (finder, palette, pick lists) dim the screen behind them; non-modal ones (completion, hover, hints, notifications) do not." Section 3: GUIDE (`#30364b` dark, `#d8dce8` light) is used for "Indent guides, whitespace marks, the dimmed backdrop text". Section 8, Finder: "The screen behind is dimmed."

## Task 2: Float and notice titles sit on the left with a dim count

- Source: docs/queue-feature.md, Pool item 6 (Facet waves); docs/backlog/carat/adapters/frame_presenter.rb.md; docs/backlog/carat/plugins/finder/plugin.rb.md
- Heading: `float-polish`; "### The float key's layout is read in two classes at carat/adapters/frame_presenter.rb"; "### The grep picker's title keeps its two-count form"
- Where: carat/adapters/float_painter.rb:341 (paint_title centers the title), :334 (a float's title), :204 (a notification's title); carat/adapters/frame_presenter.rb:450, :466, :487 against carat/adapters/float_painter.rb:111 (the float key's offsets); carat/plugins/finder/plugin.rb:507 (the grep title, built in refresh at :494 from GREP_TITLE at :56)
- Accepted when: adapters_float_painter rows for a float title and a notification title drawn from the left corner (`╭ Files 2069`) with the count dim, and an editor_finder_grep row for the grep title in the one `Name N/M` form, fail before the fix; the float key's box queries move into FloatPainter with the existing float rows unchanged; the closed rows leave docs/design.md section 7, whose sentence naming `float-polish` in docs/queue-feature.md changes with them
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `float-polish` (T2 user request, estimated medium), which the sprint-30 queue gave the float key heading below. Its design, docs/design.md section 1: "Quiet frames. A float has rounded corners `╭╮╰╯` in BORDER, a tone quieter than its text; its title sits on the left of the top border with a dim count (`Files 2069`)". Section 7, Known drift: "Float titles are centered | `carat/adapters/frame_presenter.rb:737`, `:744` | `float-polish`" and "Notice titles are centered | `carat/adapters/frame_presenter.rb:550` | `float-polish`" (lines at `6bb8f2a`; the title is now painted by carat/adapters/float_painter.rb:341).
  The backlog entry, whole, from docs/backlog/carat/adapters/frame_presenter.rb.md:
  ### The float key's layout is read in two classes at carat/adapters/frame_presenter.rb
  - Location: `carat/adapters/frame_presenter.rb` `forget_rows`, `compare_boxes`, `covers?` (walking by `FloatPainter::STRIDE`), and `carat/adapters/float_painter.rb` `build_float_key`, `add_notice_boxes`.
  - Why: the presenter reads the box rows and columns at offsets 0 to 3 of each `STRIDE` group the float painter writes, so a change of the key's layout must be made in both files.
  - Fix: give `FloatPainter` the box queries over a key (`covers?`, and a row range per box the presenter iterates for `forget_rows` and `compare_boxes`), so only it knows the offsets.
  - Also: carat/adapters/float_painter.rb
  - Category: editor
  - Added: 2026-11-22
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/plugin.rb.md:
  ### The grep picker's title keeps its two-count form
  - Location: carat/plugins/finder/plugin.rb (refresh, GREP_TITLE and Grep#counts)
  - Why: the palette and the other pickers read `Name N/M`, the grep picker `Grep F of M files, L of N lines`, so the title form is not yet one for every picker.
  - Fix: decide one count for the grep title (matching lines over lines read) with the files count moved to the border or dropped, with float-polish's title work.
  - Category: plugins
  - Added: 2026-11-23

## Task 3: Split separators follow the border style and ascii

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `separator-styles`
- Where: carat/adapters/frame_presenter.rb:109 (SEPARATOR `│`), :111 (ROW_SEPARATOR `─`), drawn at :284 and :698; carat/domain/border_style.rb:11 (the styles of option.winborder)
- Accepted when: adapters_frame_presenter rows for a vertical and a horizontal split drawing their separators from the border style in the Facet look (`│` and `─` in BORDER, design section 1), under another option.winborder style, and under option.icons ascii fail before the fix
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `separator-styles`, as the queue first wrote it at `6bb8f2a`: "`separator-styles` (T2 user request, estimated small, split from border-vocabulary at f95b02a): split separators fixed `│` and `─` (`frame_presenter.rb:107`, `:109`), accepted when frame rows draw them in the Facet look and ascii." border-vocabulary left them: "The split separators and the editor's own floats keep the global option.winborder and are left for the queued separator-styles change." Its design, docs/design.md section 1: "Edges by background. Two surfaces meet where their backgrounds change (the sidebar is darker than the editor), with no glyph. A line is drawn only between two windows of the same color, in the quiet BORDER tone." Section 4: "`│` solid | ... a split between two windows of one color (BORDER) | Never a row mark".

## Task 4: One meaning per glyph

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `glyph-audit`
- Where: carat/domain/icons.rb:58, :66, :67, :68, :69 (the unicode file and diagnostic glyphs), :85 to :90 (the kind glyphs), :93 to :95 (the git signs), :99, :132, :134 (the ascii `+`)
- Accepted when: domain_icons rows that each clash of docs/design.md section 4 has one meaning (`◆`, `◈`, `▸`, `◇`, `▣`, the ascii `+`), that completion kinds are letters, that the git signs are `▎` added and changed and `▁▔` deleted with `┃` left to the scrollbar thumb, fail before the fix; the `▎` clash with the selected row is settled in docs/design.md section 4, and the closed rows leave section 7
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `glyph-audit`, first queued as "`glyph-audit` (T2 user request, estimated small, Facet wave 2): ◆ ◇ ◈ ▣ ▸ mean two things each, 7 vertical marks." Its design, docs/design.md section 4: "Completion kinds become letters, so the kind icons stop sharing the marks above. The open clashes the glyph audit settles, one meaning for each: `◆` information versus the constant icon. `◈` the ruby icon and the class icon, now also the AI's. `▸` the folder icon versus the property icon. `◇` a hint versus the keyword icon, and `▣` the JSON icon versus the module icon. `+` in the ascii set: the closed folder, ahead, and added. `▎` the selected row versus the git sign. `┃` the scrollbar thumb versus the git added sign, which ships as `┃`." Section 7, Known drift, each closed by `glyph-audit`: "`◆` is information and constant | `carat/domain/icons.rb:66`, `:90`"; "`◈` is ruby and class | `:68`, `:85`"; "`▸` is folder and property | `:58`, `:87`"; "`◇` is hint and keyword | `:67`, `:88`"; "`▣` is JSON and module | `:69`, `:86`"; "The git signs ship `┃` added and `┇` changed, while `┃` is the scrollbar thumb only | `:93`, `:94`"; "The deleted git sign ships `▁` alone, where the table decides `▁▔` | `:95`"; "`+` is the closed folder, ahead, and added in ascii | `:99`, `:132`, `:134`". Section 8: "Vertical marks. Reduce to the guide `┊`, scope and splits `│`, and the row `▎`."

## Task 5: Plugin float and palette tokens keep their bounds and lengths

- Source: docs/queue-feature.md, Pool item 6 (Facet waves); docs/backlog/carat/use_cases/plugins/plugin_syntax.rb.md; docs/backlog/carat/use_cases/discovery/follow_palette.rb.md; docs/backlog/carat/use_cases/plugins/window_requests.rb.md
- Heading: `plugin-ui-tokens` (disputed Low (3)); "### A tokenizer's token length reaches the painter uncut"; "### The palette's PmenuExtra token may give an end column as its length"; "### Each float request resolves the same float three times (sprint-23 review quality)"
- Where: carat/use_cases/plugins/window_requests.rb:434 (style_refusal's start column bound), :407 (unlisted_float_tab), :416 (float_in), :291 (set_float_lines); carat/use_cases/plugins/plugin_syntax.rb:82, :84 (copied_tokens' start bound and length cut); carat/use_cases/discovery/follow_palette.rb:228 (the PmenuExtra token)
- Accepted when: an editor_palette row reading a key cell's group (not PmenuExtra) fails before the fix; one helper returns the plugin's unlisted float for set_float_lines and style_float with the existing float rows unchanged; a style_float span starting at column 1 << 40 and a plugin token of length 1 << 40 each have a row, kept as the disputed security Low (3)'s and the token length's checks
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `plugin-ui-tokens` (T2 user request, estimated medium), which the sprint-23 plan gave the 4 float span entries: "### A tokenizer's token length reaches the painter uncut", "### The palette's PmenuExtra token may give an end column as its length", "### style_float checks a span's start column only from below (sprint-23 review security Low (3), disputed)", "### Each float request resolves the same float three times (sprint-23 review quality)". The disputed security Low (3): "style_float checks a span's start column only from below ... a plugin may pass a span start column near the integer maximum, which the reviewer feared the painter adds to a length and overflows in compiled code; the skeptic disputed it at 8769f46 ..., so it is kept as a disputed security Low. Fix: refuse a start column above LONGEST_SPAN in style_refusal and in PluginSyntax#copied_tokens, so both span paths check the same bounds, with a test of a start column of 1 << 40." Its backlog entry was closed by plugin-host-lows (8505506, "LONGEST_SPAN on both span paths"), and copied_tokens now also cuts a token's length to LONGEST_SPAN (plugin_syntax.rb:84); the security Low stays named in this task, disputed, and the task confirms both bounds with a row each rather than reopening them.
  The backlog entry, whole, from docs/backlog/carat/use_cases/plugins/plugin_syntax.rb.md:
  ### A tokenizer's token length reaches the painter uncut
  - Location: carat/use_cases/plugins/plugin_syntax.rb `copied_tokens` and carat/adapters/frame_presenter.rb `paint_tokens`
  - Why: `copied_tokens` keeps any length of 1 or more, and `paint_tokens` adds it to the start column before cutting at the line's size, so a plugin token with a length near the integer limit makes that sum overflow if Spinel's integers are fixed width; `style_float` cuts its span lengths to `LONGEST_SPAN` for this reason, the tokenizer path does not.
  - Fix: cut the length in `copied_tokens` (or compare `from + length` as `length > size - from` in `paint_tokens`), with a test of a token whose length is 1 << 40.
  - Also: carat/adapters/frame_presenter.rb
  - Category: plugins
  - Added: 2026-11-20
  The backlog entry, whole, from docs/backlog/carat/use_cases/discovery/follow_palette.rb.md:
  ### The palette's PmenuExtra token may give an end column as its length
  - Location: carat/use_cases/discovery/follow_palette.rb `styles`, the `tokens << char_count(line, Domain::DisplayWidth.bytes_within(line, room + NAME_WIDTH))` line
  - Why: a `SyntaxLine` token is (start column, length, group), but this pushes the column where the name's column ends, so the run reaches past the name into the key column, which would then draw in PmenuExtra; no test reads a key cell's group.
  - Fix: push that end column less `from` as the length, and add a palette test reading a key cell's group.
  - Category: editor
  - Added: 2026-11-20
  The backlog entry, whole, from docs/backlog/carat/use_cases/plugins/window_requests.rb.md:
  ### Each float request resolves the same float three times (sprint-23 review quality)
  - Location: carat/use_cases/plugins/window_requests.rb:370 (`unlisted_float_tab`), :281 (`set_float_lines`), :308 (`style_float`).
  - Why: unlisted_float_tab resolves the float through float_in after own_float_tab already did, and both requests call float_in(index, id) again, three lookups per request; picker-styles-b's quality advisory (its run state note 2) raised the same copy.
  - Fix: one private helper returning the plugin's unlisted float or nil, used by both requests in place of unlisted_float_tab plus float_in, with the existing float tests unchanged.
  - Category: plugins
  - Added: 2026-11-20

## Task 6: The finder is one frame with its keys in the border

- Source: docs/queue-feature.md, Pool item 6 (Facet waves); docs/backlog/carat/plugins/finder/plugin.rb.md
- Heading: `finder-refined`; "### The grep preview's matched line has the bar but no fill or color"; "### The finder's rows lack the dim folder and the sapphire matched letters"; "### The finder styles its rows with group ids it never checks"
- Where: carat/plugins/finder/plugin.rb:578 (float_at, the separate floats), :586 (list_lines), :617 (style_list), :569 (preview_lines), :161 and :162 (the unchecked group ids); carat/plugins/finder/grep.rb:239 (preview), :257 (the matched line's mark)
- Accepted when: editor_finder rows for one frame holding the query row, the list, and the preview joined by `┬` and `┴`, titled on the left with the count, with `⏎ open ^s split ^v vsplit ^t tab` in the bottom border, rows with the folder dim and the matched letters sapphire at every color depth, an editor_finder_grep_preview row for the matched line's mark as docs/design.md decides it, and a row with a host double refusing the two group names, fail before the fix
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `finder-refined` (T2 user request, estimated medium), which took finder-rows' 3 findings ("finder-refined (3 headings)"). Its design, docs/design.md section 8: "Finder. One frame holds the query row, the list, and the preview (the query row is the float's first text row today, the prompt `> ` and the typed text with the bar cursor in it, the command-line row blank, and the palette and every picker take the same row and the `Name N/M` title; the joined frame is `finder-refined`), joined by `┬` and `┴`, titled on the left with the file count (`Files 2069`), with `⏎ open ^s split ^v vsplit ^t tab` in the bottom border. Rows: the folder dim, the file name bright, the matched letters sapphire, the selected row marked as in section 5. The screen behind is dimmed." Section 1: "the keys that matter sit in the bottom border ... Panes inside one frame are joined by `├ ┤ ┬ ┴`."
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/plugin.rb.md:
  ### The grep preview's matched line has the bar but no fill or color
  - Location: carat/plugins/finder/plugin.rb (preview_lines, the grep preview passing MARK to Grep#preview), carat/plugins/finder/grep.rb:174
  - Why: design section 5 marks a selected row with the sapphire bar, the selection fill, and a bold label; the preview's matched line now starts with the same `▎ ` but in plain NormalFloat text, so the bar is not sapphire there and the line carries no fill, which may read as a second selected row or as a mark without its color.
  - Fix: decide in docs/design.md how the preview marks its matched line (a sapphire bar alone, or the fill); then style the preview float after each fill with style_float, a PmenuMarkSel span on the bar and, if the fill is chosen, the line as its selected row, with a test under truecolor, 16 colors, and NO_COLOR.
  - Also: carat/plugins/finder/grep.rb, docs/design.md
  - Category: plugins
  - Added: 2026-11-22
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/plugin.rb.md:
  ### The finder's rows lack the dim folder and the sapphire matched letters
  - Location: carat/plugins/finder/plugin.rb (list_lines, style_list), docs/design.md section 8 (Finder)
  - Why: the Finder note of design section 8 draws the folder dim, the file name bright, and the matched letters sapphire; the rows now carry the selected row's look only, so the folder and the matched letters still read in the row's text color.
  - Fix: have Matcher and Grep report the matched columns, and add PmenuMatch spans for them and a dim span for the folder part of each row in style_list, keeping the finder within PICKER_BUDGETS, with snapshots at every color depth.
  - Also: docs/design.md
  - Category: plugins
  - Added: 2026-11-22
  The backlog entry, whole, from docs/backlog/carat/plugins/finder/plugin.rb.md:
  ### The finder styles its rows with group ids it never checks
  - Location: carat/plugins/finder/plugin.rb (activate, style_list)
  - Why: activate keeps the number of syntax_group("PmenuMarkSel") and syntax_group("PmenuLabelSel") without checking the response; on a host that refused the names the ids would be 0 and every style_float would fail with "No float group 0", leaving the highlighted row with no fill. It cannot arise today, since the finder is compiled with the host at API 2.15, so it was recorded rather than given an untestable branch.
  - Fix: when either response fails, style the row with no spans (the selection fill alone), and test it with a host double that refuses the names.
  none
  - Category: plugins
  - Added: 2026-11-22

## Task 7: The key hints dock above the status bar

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `key-hints-dock`
- Where: carat/use_cases/discovery/show_key_hints.rb:158 (open, a float centered at the bottom of the editor), :178 (its spec), :142 (title)
- Accepted when: editor_key_hints rows for the hints docked at the bottom above the status bar in four columns, titled `␣ leader` on the left with `⌫ back Esc close` in the border, groups (`+files`) in sapphire and single actions plain, and the pending keys dim at the right of the command line, fail before the fix
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `key-hints-dock` (T2 user request, estimated medium). Its design, docs/design.md section 8: "Key hints. Docked at the bottom above the status bar, four columns, titled `␣ leader` on the left with `⌫ back Esc close` in the border; groups (`+files`) in sapphire, single actions in plain text, short labels; pending keys show dim at the right of the command line. Two key styles: bold when the surface waits for that key, plain when it is only available." Section 4: "`⌫` | Back, in the key hints' border". Section 1: hints are a non-modal float and do not dim the screen.

## Task 8: The start screen's gem is drawn in half blocks

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `start-gem`
- Where: carat/domain/start_art.rb:32 (GEM, the gem's letter table), :16 (StartArt's frames); carat/domain/start_screen.rb:71 (paint)
- Accepted when: a test card of the gem first, then editor_start_screen rows for the last frame drawing the gem in `▀` cells with two colored halves, the sparkle sapphire, the version dim, and the hints in two columns, a row for each of the six reveal steps, and a 16-color row keeping the triangles, fail before the fix
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `start-gem` (T2 user request, estimated medium), first queued as "`start-gem` (a test card first)". Its design, docs/design.md section 8: "Start screen. The gem is drawn with `▀`, two colored halves per cell, from a small table in Ruby; no image. The sparkle is sapphire; the six-step reveal stays; the version is dim; the hints sit in two columns; the triangles stay at 16 colors." Section 4: "`▀` | The start screen's gem, two colored halves per cell | Sapphire sparkle". Section 1: "Motion. None, except the start screen's gem reveal and a 4 fps spinner in its own status cell; reduced motion freezes both."

## Task 9: The cursor line's diagnostic shows after the code

- Source: docs/queue-feature.md, Pool item 6 (Facet waves)
- Heading: `diagnostic-text`
- Where: carat/adapters/frame_presenter.rb:1141 (paint_diagnostic puts the message at column 0), called at :1195 for the message row
- Accepted when: editor_lsp rows for the cursor line's diagnostic drawn after its code, dim and cut with `…` at the window's edge and absent from the message row, for another line's error and warning a sign and a plain underline, and for another line's information and hint the sign alone, fail before the fix
- Entry: the whole queue line, Pool item 6 of docs/queue-feature.md: "6. Facet waves (T2 user request, estimated medium each): `dim-backdrop`, `float-polish`, `separator-styles`, `glyph-audit`, `plugin-ui-tokens` (disputed Low (3)), `finder-refined`, `key-hints-dock`, `start-gem`, `diagnostic-text`, `explorer-git`." This item: `diagnostic-text` (T2 user request, estimated medium), first queued as "`diagnostic-text` (cursor line only)". Its design, docs/design.md section 2: "R6, diagnostic messages. After the code, on the cursor line only, dim and cut with `…`; other lines get the sign and a plain underline (errors and warnings only; curly and colored underlines are not reliable in the macOS terminal)." R5: "Sign column. Always on, one cell (`option.signcolumn yes`); git and diagnostics share it, the most important wins: error, review, warning, AI, info, suggestion, git."

## Task 10: One accent for the sidebar header and the selected rows

- Source: docs/design.md section 7 (Known drift, the closing item `one-accent`); docs/backlog/carat/adapters/frame_presenter.rb.md; docs/backlog/carat/adapters/tab_bar.rb.md; the user's request of 2026-12-03
- Heading: `one-accent`; "### The current row's label is not bold"; "### The head reuses three existing groups"
- Where: carat/adapters/frame_presenter.rb:764 (paint_header: a sidebar with two views in TabLineFill, the shown title in TabLineName at :780), :888 (paint_marked_row: the fill and the bar, no bold label); carat/adapters/float_painter.rb:311 (float_group: a menu's selected row as the PmenuSel band, the palette's and the editor's menus); carat/adapters/tab_bar.rb:131 (paint_head, Normal, NonText, and MsgDim lifted onto the sidebar layer); carat/domain/themes.rb:139 (PmenuSel), :181 (TabLineName); carat/domain/highlight.rb:171 (the UI group names, where the head's own groups are added); docs/design.md:94 (section 5, One accent), :113 (section 7's sentence naming `one-accent` as a planned item), :117 and :118 (its two `one-accent` rows, lines at `6bb8f2a`)
- Accepted when: the delivery first reads each `one-accent` row of docs/design.md section 7 at HEAD, a row a merged change already closed leaving the table with that change named; then adapters_float_painter and adapters_frame_presenter rows that fail before the fix: a menu's selected row (the palette, the completion menu, a pick list) drawn as section 5's selected row, the sapphire `▎` in PmenuMarkSel, the SELECTION fill, and a bold label in PmenuLabelSel, with no band; a plugin's marked row (the explorer's current row) with its label bold; a sidebar header of two views with the shown title bright and no fill; adapters_tab_bar rows for the head drawn in its own groups (project, dot, branch) with no reuse of Normal, NonText, and MsgDim; each at truecolor, 16 colors, and NO_COLOR; the closed rows leave section 7 with the sentence naming `one-accent` as planned
- Entry: the user's request of 2026-12-03: "Add task one-accent: the sidebar-header fill and the four selection looks drifting from the one accent, with the two backlog entries waiting on it." Its design, docs/design.md section 5: "Sapphire marks "this one", and it fills only the mode pill. Everywhere else it is a mark or a text color." and "A selected list row is the sapphire `▎`, the SELECTION fill, and a bold label; no row also takes a `>` or `›`." Section 7, Known drift: "The sidebar header is a sapphire fill | `carat/adapters/frame_presenter.rb:992` | `one-accent`" and "Four selection marks: the palette band (PmenuSel) | `carat/adapters/frame_presenter.rb:714` | `one-accent`" (lines at `6bb8f2a`; finder-rows closed the finder's `> ` and explorer-rows the explorer's `›`, the other two of the four).
  The backlog entry, whole, from docs/backlog/carat/adapters/frame_presenter.rb.md:
  ### The current row's label is not bold
  - Location: `carat/adapters/frame_presenter.rb` (`paint_marked_row`)
  - Why: `docs/design.md` section 5 gives a selected row a bold label; only the fill and the bar are drawn.
  - Fix: also fill the cells after the icon with `PmenuLabelSel`, or fold it into the `one-accent` change that unifies the four selection marks.
  - Also: docs/design.md
  - Category: editor
  - Added: 2026-11-24
  The backlog entry, whole, from docs/backlog/carat/adapters/tab_bar.rb.md:
  ### The head reuses three existing groups
  - Location: `carat/adapters/tab_bar.rb`, `paint_head` (Normal, NonText, MsgDim lifted onto the sidebar layer)
  - Why: the groups are named for other uses, so a theme author cannot restyle the head alone; the council's `one-accent` item adds a bold no-fill group the head could take.
  - Fix: when `one-accent` adds its groups, give the head its own (project, dot, branch) and drop the reuse; the tests name the groups by id, so they change with it.
  - Category: editor
  - Added: 2026-11-23

## Task 11: The status bar shows progress as a dim ellipsis and one spinner cell

- Source: the user's request of 2026-12-03 (no queue line holds it)
- Heading: `status-spinner`
- Where: carat/adapters/status_bar.rb:60 (BAR_CELLS, the 10-cell progress bar), :61 (BAR_RUN), :182 (the progress segment added), :272 (paint_entry's progress branch), :310 (bar?, reduced motion), :369 (progress_width), :381 (paint_bar); carat/domain/status_slots.rb:59 (set_progress, its percent and step); carat/adapters/input_controller.rb:100 (pump), :153 (next_timeout, the loop's wait deadline a spinner frame needs); carat/ports/clock_port.rb:7 (now, the clock the delay and the minimum time read); docs/design.md:18 (section 1, Motion: "a 4 fps spinner in its own status cell; reduced motion freezes both"), :78 (section 4, the `…` row), :109 (section 6, "never a progress bar")
- Accepted when: adapters_status_bar rows that fail before the fix: progress drawn as its label, a dim `…`, and one spinner cell, with no bar cell at any percent; the cell steps through ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ at 4 frames a second, and through an ascii frame set under option.icons ascii and NO_COLOR; with option.reducedmotion the cell holds one frame; with a fake clock, progress that ends before the show delay never draws the segment, and a segment once shown stays for the minimum time after its progress ends, so git tasks run on every buffer switch never make it blink; docs/design.md section 1 Motion and section 4 name the frames, the ascii fallback, the delay, and the minimum time
- Entry: the user's request of 2026-12-03: "Add task status-spinner: the status bar's 10-cell progress bar (carat/adapters/status_bar.rb:60) becomes a dim ellipsis and one spinner cell, frames the braille dots the user chose (⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏) with an ascii fallback, recorded in docs/design.md section 1 Motion and section 4; shown only after a short delay and kept a minimum time once shown, so git tasks on every buffer switch never make it blink."

## Task 12: An empty view names its key

- Source: the user's request of 2026-12-03 (no queue line holds it)
- Heading: `empty-states`
- Where: carat/plugins/finder/plugin.rb:47 (EMPTY, "No match"), :590 (list_lines writing it); carat/plugins/explorer/plugin.rb:464 (tree_lines), :488 (refresh); carat/plugins/explorer/tree.rb:166 (lines, an empty folder listing no entry); carat/use_cases/complete_command_line.rb:47 ("No matches  Esc close", the key-naming form an empty state already takes); cited: carat/use_cases/discovery/follow_palette.rb:47 (the palette's own "No match"); docs/design.md:109 (section 6, Empty and loading states)
- Accepted when: editor_finder rows for a query that matches nothing showing one dim sentence that names the key that leaves (`no matches` with `Esc close`, as section 6 spells it), and editor_explorer rows for an empty folder showing a dim `Empty folder` with its one key, fail before the fix; a key section 6 does not yet name is decided in docs/design.md first; ascii and NO_COLOR rows keep the text plain
- Entry: the user's request of 2026-12-03: "Add task empty-states: an empty view names its key (the finder's "No match", the explorer's empty folder)." Its design, docs/design.md section 6: "An empty surface says one dim sentence and names one key (`Empty folder`, `no matches` with the key that leaves)."
