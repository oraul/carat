# Sprint 20261204T152748Z

Decisions: the user's requests of 2026-12-04 plan three sprints, one sprint file each, on a new track D, delivered in this order in the next free delivery slot: (1) reading view, the look (docs/sprints/sprint.20261204T152748Z.md), (2) reading view, navigation (docs/sprints/sprint.20261204T152749Z.md), (3) Mermaid diagrams (docs/sprints/sprint.20261204T152750Z.md); track B becomes facet (docs/sprints/sprint.20261202T093540Z.md), features (docs/sprints/sprint.20261203T220601Z.md), Glass warm round 2 (not yet planned), the reading-view sprint leaving track B for track D, all recorded in the Decisions of docs/queue-feature.md; why, in the user's words when asked how to order them ("Both on D now (Recommended)"): "Plan the reading-view sprint and the Mermaid sprint together now, both on track D: reading view first, then Mermaid, in the next free slot. Track B becomes facet, features, Glass warm round 2. The reading view uses palette tokens, so round 2's palette applies to it afterwards."; the content comes from two design councils (the reading view, and the Mermaid engine) the user read and decided on 2026-12-04, and what each task needs of them (rules, caps, drawings) is copied into these files; on the reading council the user answered "Yes to all five recommendations": links underlined on reading surfaces only, recorded in docs/design.md; strong text bold, recorded in docs/design.md as content emphasis, not chrome; faint rounded flowchart nodes; the keyword colour muted one step, a palette move that belongs to Glass warm round 2, which will retune the palette, and to none of these three sprints; the fourth answer (Mermaid as a plugin behind a hook) is superseded by the user's later decisions; on the reader seam the user answered "Please!": the engine takes a format-neutral model and Mermaid is its first reader (FlowGraph renamed from MermaidGraph, SequenceModel, a reader table keyed by fence language in the domain, the engine files naming no Mermaid constant, a later plugin hook attaching at this seam); on the engine council's five questions the user answered "All recommended": (1) the engine lives in core now, shaped as step(units) so a plugin hook can wrap it later at the reader seam, (2) the caps are 140 sequence messages, a canvas of figure width by 420 rows, 250k work units per diagram and 1M per file, (3) a one-time shift of the text below a visible diagram when the height estimate misses is accepted, (4) a setting reading.diagram_ascii, off by default and part of the cache key, draws diagrams in ASCII glyphs, (5) diagrams fit the figure width (window width minus 4); async, which the user asked to keep in mind ("Remember the async"): every piece of work that can run longer than a frame goes through the existing async port (docs/architecture.md, Concurrency; Domain::AsyncTask, carat/drivers/fiber_runner.rb in the app, carat/doubles/manual_async.rb in tests, with submit, cancel, pass, tick, take_applied, and overrun), never a thread or a timer of its own, and the editor reads keys between slices; sprint 1's formatting stays synchronous within the existing READING_RAW_LIMIT, sprint 2 schedules its rebuilds through the port, sprint 3 draws its diagrams through it; this sprint is (1), the look: the reading council's sprint 1 tasks 1 to 11, 17, and 18, as tasks 1 to 13 here in that order; its formatting stays synchronous on the editor thread within the existing READING_RAW_LIMIT (carat/domain/markdown_text.rb:49), no task submitted, task 1 holding the row that proves it; the colour values are those of the current palette mapped to the new highlight ids, and the warm hex values of the council are the target Glass warm round 2 retunes them to later, not values this sprint sets; the hover and completion docs share FormatDocs, so the floats stay as they are, the surface request keeping them unchanged; the queue item markdown-reading-e leaves Pool item 7 of docs/queue-feature.md for task 1, `vim-folds-d` staying on that line; backlog entries that a task fixes anyway move into it whole and leave their backlog files: "Documentation floats draw tables with no test or spec saying so" (docs/backlog/carat/use_cases/docs/format_docs.rb.md) into task 1, "The documentation formatter's periodic findings" (docs/backlog/carat/domain/markdown_text.rb.md) into task 6, "MarkdownText.split_cells copies each cell a character at a time", "MarkdownText cell_lines repeats the wrap's cut-finding loop", and "A pipe line right after a table is drawn as a table row" (docs/backlog/carat/domain/markdown_text.rb.md) and "Findings of markdown-reading-c after its package step" (docs/backlog/carat/domain/docs_text.rb.md) into task 9, and "A fence's short name is never highlighted" (docs/backlog/carat/use_cases/docs/format_docs.rb.md) into task 10; the other entries of those four backlog files stay where they are; the sweep sprint (docs/sprints/sprint.20261204T002453Z.md) holds "Small surface and wording tidy of the sweep", whose framed-flag part (format_docs.rb:36, markdown_text.rb:261 at its planning) task 1 removes too, and the features sprint (docs/sprints/sprint.20261203T220601Z.md) task 3 counts format code points in markdown_text, so whichever delivery lands later triages its part against main as it then stands; the reading view is drawn in the editor window as today (a scratch buffer owned by "reading"), its margins and marks being text of the view's rows so the cursor, search, and yank see the drawn text; the Where lines give the lines of main at planning (0fea9ab); every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget), as the queue's header asks; change name for delivery: reading-look, branch feature/reading-view-look.

## Task 1: The formatter takes a surface request, reading or float, in place of the framed flag

- Source: docs/queue-feature.md, Pool item 7 (`markdown-reading-e`); the user's request of 2026-12-04, the reading council's sprint 1 task 1; docs/backlog/carat/use_cases/docs/format_docs.rb.md, "Documentation floats draw tables with no test or spec saying so"
- Heading: `markdown-reading-e`; Documentation floats draw tables with no test or spec saying so
- Where: carat/use_cases/docs/format_docs.rb:118 and :119 (call's bare positional `framed` bool beside two caps), :123 (the wrap call); carat/domain/markdown_text.rb:261 (wrap(doc, width, set, row_limit, framed)) and :265 (the framed branch); carat/use_cases/docs/toggle_reading.rb:50 (passes true); carat/use_cases/docs/show_hover.rb:63 and carat/use_cases/completion/show_completion_docs.rb:87 (pass false); test/adapters_hover.rb (the float rows); test/use_cases_toggle_reading.rb; openspec/specs/markdown-reading/spec.md:107 (the framing requirement) and openspec/specs/hover-docs/spec.md; README.md (its sentence on the floats, if it still has one)
- Accepted when: rows that fail before the fix: FormatDocs#call and MarkdownText.wrap take one surface value, a small domain value naming the reading surface or the float surface and carrying the layout the reading surface needs (the measure, the margin, and the figure width of task 4), with no bare positional bool left; ToggleReading asks for the reading surface, ShowHover and ShowCompletionDocs for the float surface; every existing float row of test/adapters_hover.rb passes unchanged, and a hover row and a completion-docs row each holding a table draw it as today (the backlog entry), the markdown-reading or hover-docs spec and the README's sentence on the floats (when the README still describes them) saying that documentation floats draw tables the same way; toggling a file of READING_RAW_LIMIT bytes formats synchronously and submits no task (the port's running list empty after the toggle), the sprint's async row; `make test-one T=test/adapters_hover.rb` and `make test-one T=test/use_cases_toggle_reading.rb` pass
- Entry: the whole queue line, Pool item 7 of docs/queue-feature.md: "7. `vim-folds-d`, `markdown-reading-e` (T2, estimated medium each, pushed back 5, 9, reason: UI first)." This item: `markdown-reading-e` (T2, estimated medium). Its earlier scope, from the archived markdown-reading-d change, was "rules and list gaps, the user's other two reading-view parts", which tasks 7 and 11 of this sprint draw; the sweep's tidy entry queued its framed-flag part in it ("pass one layout value"). The reading council's sprint 1 task 1, as the user's request names it: "Replace the bare `framed` flag with a surface request (reading or float), so the floats stay unchanged (markdown-reading-e). Medium." The user's request: "The hover docs share FormatDocs, so the floats stay as they are (the surface request keeps them unchanged)." The backlog entry, whole, as docs/backlog/carat/use_cases/docs/format_docs.rb.md held it:
  ### Documentation floats draw tables with no test or spec saying so

  - Location: carat/use_cases/docs/format_docs.rb:38, test/adapters_hover.rb, README.md, openspec/specs/markdown-reading/spec.md
  - Why: parse now draws tables at the width for the K and completion documentation floats too, but the spec and README name only the reading view and no hover test shows a table, so the float behavior is unproven.
  - Fix: say in the README sentence on the floats and in the spec that documentation floats draw tables the same way, and add one float row with a table to test/adapters_hover.rb.
  - Also: test/adapters_hover.rb, README.md, openspec/specs/markdown-reading/spec.md
  - Category: editor
  - Added: 2026-11-17

## Task 2: design.md records the reading glyphs, the link underline, and strong bold

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 2 and the user's answers to its questions 1 and 2 (no backlog entry or queue line holds it)
- Heading: `reading-design-rows`
- Where: docs/design.md:13 (Hierarchy by tone: bold only for the one thing that leads), :28 (R6: a plain underline marks a diagnostic), :55 to :92 (section 4, Glyphs: `▲` warning at :64, `│` never a row mark at :68, `⋯` a closed fold's count at :76, `↪` a wrapped row at :79, `·` a whitespace mark at :80), :130 (section 8, Elements)
- Accepted when: docs/design.md's section 4 holds rows for `•` (a bullet, faint), `◦` (a level-2 bullet, faint), `○` (an open task, faint), `✓` (a done task, dim), `¹` and the other superscript digits (a footnote reference, dim), the 6-cell rule `──────` (a thematic break on a reading surface, faint, centred), the `↪` row widened to wrapped code rows on reading surfaces, and the diagram glyphs drawn only inside a drawing (`╭╮╰╯` rounded nodes and block frames, `─` and `│` solid lines, `┄` and `┆` dotted lines and replies, `▶◀▲▼` arrowheads in dim), each row saying how it keeps one meaning per glyph: the arrowhead `▲` beside the warning `▲` (an arrowhead only inside a drawing; the warning in a sign, a count, or a callout), the lifeline `│` (a drawing's line, never a row mark), `⋯` (the front-matter row's count, a count as the closed fold's), and `·` (the separator of a reading label such as `diagram · not drawn`, beside the whitespace mark, which is off by default); section 1 says strong text is bold on reading surfaces as content emphasis, not chrome, so the one-bold rule still holds for chrome; R6 says links are underlined on reading surfaces only, where no diagnostic is drawn, the plain underline meaning a diagnostic everywhere else; section 8 gains a Reading view element note (the centred measure, the tone ladder, no boxes, the reading winbar and status bar) matching tasks 3 to 13; the keyword colour is not touched (Glass warm round 2 moves it); `make docs-lint` passes
- Entry: the reading council's sprint 1 task 2: "design.md for Glass warm reading: rows for `◦ ○ ✓ ↪ ¹`, the 6-cell rule and the diagram glyphs; the link-underline and strong-bold rules; kw muted one step. Small." The user's decisions: "links underlined on reading surfaces only, recorded in design.md; strong text bold, recorded in design.md as content emphasis, not chrome"; "keyword colour muted one step (this palette move belongs to Glass warm round 2, which will retune the palette, not to these sprints)". The council's questions as the user answered them: "1. Should links be underlined? design.md says an underline means a diagnostic, but the reading view has no diagnostics. Recommended: yes, underline links on reading surfaces only, and record that in design.md. 2. Should strong text be bold? design.md keeps bold for the one thing that leads, but bright alone is nearly invisible. Recommended: yes, bold. Record that content emphasis is not chrome." The council's reason for dropping bright-only strong: "It is invisible at 256 and 16 colours."

## Task 3: Reading highlight ids and tones in both themes

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 3 (no backlog entry or queue line holds it)
- Heading: `reading-tones`
- Where: carat/domain/highlight.rb:137 to :144 (MARKUP_FIRST to MARKUP_RAW_BLOCK and COUNT 118, which every layer offset follows), :179 (the markup names); carat/domain/themes.rb:225 to :230 (the markup rows of GROUPS: heading BLUE bold, strong FG bold, italic FG italic, raw STRING, link CYAN underline, raw block DIM), :31 to :78 (the roles, FG, DIM, FAINT, FLOAT, CURSOR_LINE among them); test/domain_theme.rb (the contrast checks on the background and the cursor line)
- Accepted when: test/domain_theme.rb rows that fail before the fix: new highlight ids after MARKUP_RAW_BLOCK for the reading tones, the title (the first H1: FG bold), the minor heading (H4 to H6: DIM), the mark (bullets, rules, the table rule, band labels, `↪`: FAINT), the raise (a code span and the code band: FG on a raised background taken from an existing role, such as FLOAT), the strike (DIM), and the band label, each with a name in Highlight::NAMES and a GROUPS row on the current palette's roles (no new colour value and no new role), COUNT and the layers following; the existing rows move to the council's tones: @markup.heading (later H1 to H3) FG with no bold and no BLUE, @markup.raw FG on the raise instead of STRING, @markup.link.label FG underlined instead of CYAN; the text tones meet AA on the background and on the cursor line in carat-dark and carat-light, and in the other four palettes, which share GROUPS; the mark is held as the guides are; each has its 16-colour attributes; `make test-one T=test/domain_theme.rb` passes
- Entry: the reading council's sprint 1 task 3: "Reading highlight ids and tones (title, heading, H4+, mark, raise, link) in both themes. Small." The user's request: "The colour values are those of the current palette mapped to the new highlight ids; the warm hex values in the report are the target Glass warm round 2 retunes them to later, not values this sprint sets." The council's tokens, round 2's target and not set here: "bg #1f1c19, fg #e8e0d4, dim #a89f92, faint #766d62, raise #2a2622, cursor line #27231f, clay #d97757 (pill only)." The council's ranked problems this answers: "All headings look the same: bold sapphire for H1 and H2 alike. That spends the accent on decoration." "Marks carry borrowed meanings. Code spans are green (which means "added"), links are cyan with an underline, and `@lines` is red (which means "error")."

## Task 4: A centred 72-column measure, figures to the window width minus 4

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 4 (no backlog entry or queue line holds it)
- Heading: `reading-measure`
- Where: carat/use_cases/docs/toggle_reading.rb:25 (MEASURE = 80), :46 to :48 (the width capped at it), :50 (the format call); carat/domain/markdown_text.rb:261 (wrap at one width), :282 (the frame's inner width, at most width − 4), :538 (column_widths at the width); test/use_cases_toggle_reading.rb
- Accepted when: test/use_cases_toggle_reading.rb rows that fail before the fix: at a window width W the prose wraps at a measure of min(72, W − 4) columns and starts at a left margin of max(2, (W − 72) / 2) cells in whole cells (4 at W = 80, 2 at W = 60, 14 at W = 100), ragged right; figures (a code block, a table, and later a diagram) may grow to W − 4: a table that fits the measure starts at the margin as prose does (the mockup of task 12), a wider one grows up to W − 4 and is centred in the window, from column 2 to column W − 3 at its widest, the code band always spans columns 2 to W − 3 (task 10), and a diagram sits centred in the figure width (sprint 3); the margin is spaces in the view's rows; no prose row passes the measure; a window under 6 columns still draws, the measure at least 1; `make test-one T=test/use_cases_toggle_reading.rb` passes
- Entry: the reading council's sprint 1 task 4: "Measure and centred margin, figures to W−4. Medium." Its rules: "Measure: 72 columns, centred, left margin max(2, (W−72)/2). It re-wraps on resize. Figures (code, tables, diagrams) may grow to W−4, centred." "Paragraphs: fg, ragged right, one blank row between blocks (as today)." The re-wrap on resize is sprint 2's (its task 3). The council's ranked problem: "Text touches column 0, and the status bar is cut at the right edge." The verdict: "Rebuild the reading view as a calm page. Use a centred 72-column measure. Show hierarchy through tone and space, with no boxes. Clay should never appear on the page."

## Task 5: Headings read by tone and space, with no marks

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 5 (no backlog entry or queue line holds it)
- Heading: `reading-headings`
- Where: carat/domain/markdown_text.rb:757 (block, a heading's span to the line's end), :809 (heading?), :820 (heading_text), :1039 (wrapped, which collapses blank runs); carat/domain/themes.rb:225 (MARKUP_HEADING); openspec/specs/markdown-reading/spec.md:100 (headings drawn in their style); test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: the first H1 takes the title id (bold) with one blank row below it; a later H1 or an H2 takes the heading id, with two blank rows above and one below; an H3 takes the heading id, one blank row above and none below; H4 to H6 take the minor-heading id; no `#`, no colour, and no underline at any level; a heading starts at the margin, never hanging into it, and a long one wraps at the measure under its first word; the two rows above a heading survive the collapsing of blank runs, every other gap staying one row; the spec's heading requirement says so; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 5: "Heading tone ladder and rhythm. Small." Its rules: "Title (first H1): fg bold, one blank row below. Later H1 and H2: fg bold-free, two blank rows above, one below. They sit on the body edge and do not hang, so the page has one left edge. H3: fg, one blank row above, none below. H4 to H6: dim. No `#`, no colour, no underline at any level." Dropped by the council: "H2 underlines, and headings hanging into the margin. The first adds a mark; the second gives the page two left edges."

## Task 6: Inline marks: the code span on the raise, links underlined, strong bold, markers kept inside code

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 6; docs/backlog/carat/domain/markdown_text.rb.md, "The documentation formatter's periodic findings"
- Heading: `reading-inline`; The documentation formatter's periodic findings
- Where: carat/domain/markdown_text.rb:838 (inline), :861 (a backtick opening or closing a code span), :906 (the `*` and `_` branch, which drops a marker inside a code span or a link, neither appending nor spanning it), :883 to :903 (a link's target skipped); carat/domain/themes.rb:226 to :229; test/domain_markdown_text.rb:113 and :142 (the rows of `**` around a code span); the entry's other places at main: carat/domain/markdown_text.rb:146 and carat/use_cases/docs/format_docs.rb:108 (the two-column indent spelled as `"  "` and INDENT), carat/domain/markdown_text.rb:809 and :820 (heading? and heading_text), :1039 (wrapped, which mutates and returns out), carat/domain/buffer.rb (styles), carat/use_cases/docs/show_hover.rb, carat/use_cases/completion/show_completion_docs.rb, and carat/use_cases/docs/pin_hover.rb (the float buffer build repeated), test/lint.rb:1081 (UNTYPED_SHARED's styles line)
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: a code span keeps every byte between its backticks, so `` `**kwargs` `` reads `**kwargs` and `` `a_b_c` `` reads `a_b_c`, with no strong or italic span inside it; a code span takes the raise id (FG on the raise, no hue), in a paragraph and inside a table cell; a link's text takes the link id (FG underlined) and its target never shows inline; strong takes FG bold, italic FG italic, and `~~strike~~` the strike id (dim) with its tildes dropped; the rest of the entry's fix outline, each part checked against main first since some of its lines moved: one CODE_INDENT for the two-column indent, one heading helper for heading? and heading_text, `rows` dropped into the test, with the module comment and docs/codebase-map.md corrected, wrapped returning nothing or building its own list, one Buffer.from_docs with a SyntaxLines list for the three docs use cases (then the styles line of UNTYPED_SHARED in test/lint.rb dropped), and the named comments rewrapped; `make test-one T=test/domain_markdown_text.rb` and `make test-one T=test/adapters_hover.rb` pass
- Entry: the reading council's sprint 1 task 6: "Inline marks: code span on raise, links, strong, strikethrough. Also fix the dropped markers inside code spans (`**kwargs`). Medium." Its rules: "Strong: fg bold (see question 2). Italic: fg italic. Strikethrough: dim. Code span: fg on raise, with no hue. The tint survives inside table cells. Link: fg with a plain underline (see question 1). With the cursor on it, the target shows in dim in the status bar. The target never shows inline." The target in the status bar is sprint 2's (its task 5). Dropped by the council: "Colour on headings, links and code spans, and clay on the link under the cursor. Each colour already means something." "Inline link targets, opening URLs, and `gx`. They are noise and a security surface." The backlog entry, whole, as docs/backlog/carat/domain/markdown_text.rb.md held it:
  ## The documentation formatter's periodic findings

  - Where, at df4654c: `carat/domain/markdown_text.rb` line 299 (`inline` drops emphasis markers inside a code span; `test/domain_markdown_text.rb` line 80 asserts the garbled span), line 66 with line 76 and `carat/use_cases/docs/format_docs.rb` line 19 (the two-column fence indent spelled three times), line 202 (`heading?` and `heading_text` repeat a scan), line 35 (`rows` used only by its test, module comment at line 9 and `docs/codebase-map.md` line 602 stale), line 387 (`wrapped` mutates and returns `out`); `carat/domain/docs_text.rb` line 111 and line 83 (rows times quads, the existing scan entry); `carat/domain/buffer.rb` line 85 (`styles` a bare `Array[untyped]` shared by reference from `show_completion_docs.rb` line 111, `show_hover.rb` line 94, `pin_hover.rb` line 57, which also repeat the float buffer build); comment wraps at `show_completion_docs.rb` line 25, `show_hover.rb` line 21, `pin_hover.rb` line 15. Periodic quality, one blocking. Queue item `hover-tidy`.
  - Why it matters: `**kwargs` in a code span shows as kwargs; the indent must agree in three places for tokens to land; formatting is quadratic on every selection change.
  - Fix outline: keep marker bytes literal inside a code span and fix the row, one `CODE_INDENT`, one heading helper, drop `rows` into the test, a `SyntaxLines` list and one `Buffer.from_docs` (then drop the `styles` line of `UNTYPED_SHARED` in `test/lint.rb`, which exempts it from the shared list rule), rewrap the comments.
  - Also: test/domain_markdown_text.rb, carat/use_cases/docs/format_docs.rb, docs/codebase-map.md, carat/domain/docs_text.rb, carat/domain/buffer.rb, test/lint.rb
  - Category: editor
  - Added: 2026-11-09

## Task 7: Lists with faint bullets, nested levels, hanging numbers, and task lists

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 7 (no backlog entry or queue line holds it)
- Heading: `reading-lists`
- Where: carat/domain/markdown_text.rb:43 and :46 (BULLET and ASCII_BULLET), :236 (item?), :757 (block, the list marker read as a bullet), :969 (bullet), :989 (prefix_size), :1012 (hang), :1039 (wrapped); test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: a level-1 item draws `•` in the mark id with its text 3 cells in (`•  text`); a level-2 item draws `◦` 3 cells deeper, up to 4 levels, a deeper one drawn at level 4; a wrapped item hangs under its text; an ordered item draws its number dim and right-aligned (a list of ten items aligns `9.` under `10.`), its text at the bullet-text column; `- [ ]` draws `○` in the mark id and `- [x]` (or `[X]`) draws `✓` dim with dim text; one blank row between lists stays; under the ascii icon set each mark has a plain ASCII form, as BULLET has ASCII_BULLET; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 7: "Lists: faint bullets, `◦`, 3-cell nesting, hanging ordered items, task lists. Medium." Its rules: "Bullets: `•` faint, text 3 cells in. Level 2 is `◦` faint, 3 cells deeper, up to 4 levels, and wrapped lines hang. Ordered lists: numbers dim and right-aligned, text hanging at the bullet-text column. Tasks: open is `○` faint. Done is `✓` dim with dim text." Its list gaps were part of `markdown-reading-e`'s earlier scope (task 1).

## Task 8: Quotes and callouts in dim, with no bar

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 8 (no backlog entry or queue line holds it)
- Heading: `reading-quotes`
- Where: carat/domain/markdown_text.rb:44 and :47 (BAR and ASCII_BAR), :196 (markers, the quote depth), :975 (bar), :1012 (hang, which repeats a bar on each continuation row); test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: a quote draws dim italic, indented to the list-text column (3 cells past its block's edge), with no bar at any depth, a deeper quote 3 more cells in; a GitHub callout (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`) drops its bracket tag and starts its text with the kind word (`Note`, `Tip`, `Important`, `Warning`, `Caution`) in dim, then the text; Warning and Caution put a yellow `▲` (the warning tone) before the kind word; an unknown tag stays as text; a wrapped quote hangs at its text column; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 8: "Quotes and callouts. Small." Its rules: "Quote: dim italic, indented to the list-text column, no bar. Callout: the kind word ("Note", "Tip") in dim, then the text. Warning and Caution add a yellow `▲`. The bracket tag is dropped." Dropped by the council: "Boxes around tables, code and quotes, and the quote bar. They turn prose into a form, and `│` is never a row mark." "Callout glyphs `◆`, `◇` and a red `✖`. Those marks already mean information, suggestion and error."

## Task 9: Frameless tables, with a records fallback

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 9; docs/backlog/carat/domain/markdown_text.rb.md, "MarkdownText.split_cells copies each cell a character at a time", "MarkdownText cell_lines repeats the wrap's cut-finding loop", and "A pipe line right after a table is drawn as a table row"; docs/backlog/carat/domain/docs_text.rb.md, "Findings of markdown-reading-c after its package step"
- Heading: `reading-tables`; MarkdownText.split_cells copies each cell a character at a time; MarkdownText cell_lines repeats the wrap's cut-finding loop; A pipe line right after a table is drawn as a table row; Findings of markdown-reading-c after its package step
- Where: carat/domain/markdown_text.rb:53 to :59 (BOX and its indexes), :84, :95, :110, :112 (parse's `source` bool, a table too narrow to draw kept as its source lines), :250 (opens_block?, which already ends a table at another block), :387 (table, answering -2 for a narrow table), :425 (split_cells), :503 (add_cells, which drops a cell's spans), :518 (draw_table), :538 (column_widths), :600 (draw_row), :641 (cell_lines), :689 (border), :1012 (hang, which reads a prefix back from the text); carat/domain/docs_text.rb:63 (last_line=); openspec/specs/markdown-reading/spec.md:48, :59, and :93 (tables in borders, wrapped cells, a table ending at another block); test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix, on the reading surface (the float surface keeping its bordered tables, task 1): a table draws with no frame, its header row in dim, one faint `─` rule under the header exactly as wide as the table, its columns 3 cells apart, each column aligned as its separator row says; a cell keeps its inline marks (a code span on the raise, strong, a link); a table wider than the figure width wraps its cells first; when it still cannot fit (a column under CELL_MIN), each body row becomes a record, one row per cell of its dim header padded to the widest header plus 2 cells and its value in fg, wrapped values hanging at the value column, one blank row between records; it never scrolls sideways and never falls back to its source lines (the -2 path and the `source` bool gone, with the narrow-table test at width 15 of the entry kept as a records row); a line opening another block right after a table ends it (the existing opens_block? rows kept); the backlog entries: split_cells slices each cell at once at the unescaped pipe, one cut-finding loop shared by cell_lines and wrap (or a comment saying why not), a continuation row's hang taken from the parsed row kind rather than re-read from its text, so a plain row starting with `| ` under the ascii set gets no bar, and DocsText#append_to_last in place of the aliasing last_line=, the entry's two docs-currency parts (a removed findings file) needing nothing; the spec's table requirements say so; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 9: "Frameless tables, cell markup kept, records fallback. Large." Its rules: "Table: no frame, header dim, one faint `─` rule as wide as the table, columns 3 cells apart. The table's own alignment is honoured. Too-wide table: cells wrap first. If it still does not fit, each row becomes a record of dim headers and fg values. It never scrolls sideways and never falls back to raw source." The record layout (the dim header padded to the widest header plus 2 cells, one blank row between records) is the planner's reading of "a record of dim headers and fg values". The backlog entries, whole, as docs/backlog/carat/domain/markdown_text.rb.md and docs/backlog/carat/domain/docs_text.rb.md held them:
  ### MarkdownText.split_cells copies each cell a character at a time

  - Location: carat/domain/markdown_text.rb:219
  - Why: each cell is built by one byteslice per character, an allocation per byte on every table row parsed for the reading view and the floats.
  - Fix: track the cell's start byte and byteslice the whole run at each unescaped pipe.
  - Category: editor
  - Added: 2026-11-17

  ### MarkdownText cell_lines repeats the wrap's cut-finding loop
  - Location: carat/domain/markdown_text.rb:414 and :794
  - Why: cell_lines repeats the cut at the last space or on a character boundary that wrap writes out with spans and columns, two copies to keep in step.
  - Fix: pull out the shared cut-finding loop, or say in a comment why the two stay apart.
  - Category: editor
  - Added: 2026-11-17

  ### A pipe line right after a table is drawn as a table row
  - Location: carat/domain/markdown_text.rb:177
  - Why: table rows go on through any line holding a pipe, so a heading, list item, quote, or fence line with a pipe directly after a table is drawn as a row, while GFM ends the table where another block starts. Folded into markdown-reading-c.
  - Fix: also stop at a line that opens a block (#, >, a list marker, a fence), with a test.
  - Category: editor
  - Added: 2026-11-17

  ## Findings of markdown-reading-c after its package step

  - quality advisory the removed findings file of markdown-reading-c the package commit 1fc49d8 appended the three git-signs-status-b retro entries (check pass cost, resumed run 0 tokens, quality first pass) a second time, lines 1-14 already holding them, and left no blank line before :15 and :29; fix: drop the second copy at :29-42 and put one blank line between entries
  - quality advisory carat/domain/docs_text.rb:63 simple and elegant: last_line= stores an alias that parse then grows in place (markdown_text.rb:108-118, the flowing and flowing_row state), cleverness the flow does not need, and the archived tasks.md 1.1 names a DocsText#extend_last that does not exist; fix: one DocsText#append_to_last(text) that replaces the last row with the joined string, dropping
  - quality advisory carat/domain/markdown_text.rb:920 under the ascii set a text row starting with ' ' (a literal pipe line or a narrow table's source) is read as a quote bar prefix, so hang now repeats ' ' on every continuation row of a plain line; fix: take the hanging prefix from the parsed row kind (record the prefix length per row in DocsText at parse) rather than re-reading the text, with an as
  - quality advisory the removed findings file of markdown-reading-c docs currency: the three pipeline findings of lines 1-14 (check pass cost, resumed-run tokens, quality first pass) are appended a second time; fix: drop lines 29-42
  - quality advisory carat/domain/markdown_text.rb:108 tests beside every behavior change: the -2 path also stops a narrow table's header from joining a paragraph line right before it (key -1 while source), but only the wide table has that case (test line 248); fix: add a test/domain_markdown_text.rb case at width 15 of 'text' directly followed by a narrow table, expecting 'text' its own row
  - quality advisory carat/domain/markdown_text.rb:82 naming: the bool local source says nothing of what it tracks (inside the lines of a table too narrow to draw); fix: rename it narrow_table
  - Also: carat/domain/markdown_text.rb, test/domain_markdown_text.rb
  - Category: editor
  - Added: 2026-11-17

## Task 10: The code band, short fence names, wrapped-row marks, and the indent without colour

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 10; docs/backlog/carat/use_cases/docs/format_docs.rb.md, "A fence's short name is never highlighted"
- Heading: `reading-code`; A fence's short name is never highlighted
- Where: carat/domain/markdown_text.rb:65 (FRAME_MIN), :276 to :350 (frame and frame_line, the boxed block), :146 (the raw-block span), :712 (fence_syntax); carat/use_cases/docs/format_docs.rb:139 (the fence's word passed straight to PluginSyntax#provider as a filetype), :144 (the code past its indent); carat/domain/filetype.rb:10 (EXTENSIONS) and :31 (from_name); carat/domain/color_depth.rb:18 (detect); test/domain_markdown_text.rb, test/adapters_hover.rb
- Accepted when: rows that fail before the fix: on the reading surface a fenced block draws as a band of the raise id hung 2 cells into the margin (columns 2 to 77 at W = 80), its code at the prose column, with no frame and no padding rows; a fence named by a short name (`rb`, `sh`, `bash`, and any name Filetype's extension table resolves) is highlighted as its filetype, with a row in test/adapters_hover.rb (the backlog entry); its tokens keep the palette's syntax groups as they are; a block that is not highlighted shows its fence name (or `code` when it names none) in the mark id at the band's top right, a highlighted block no label; a code row wider than the band wraps and each continuation row starts with a faint `↪`; without colour (16 colours or NO_COLOR) the band is not drawn and the code keeps a 2-cell indent past the prose column instead; the float surface keeps its two-column indent unchanged; `make test-one T=test/domain_markdown_text.rb` and `make test-one T=test/adapters_hover.rb` pass
- Entry: the reading council's sprint 1 task 10: "Code band, short fence names, `↪` rows, the indent fallback without colour. Medium." Its rules: "Code block: a raise band hung 2 cells into the margin, so the code lines up with the prose. No frame and no padding. Code syntax uses the warm set, never diagnostic red. Short fence names (rb, sh) map to their filetype. Code label: faint, top right, only when the block is not highlighted. Wrapped code rows start with a faint `↪`. Without colour (16 colours or NO_COLOR) the band disappears, so code keeps a 2-cell indent instead." The warm syntax set is Glass warm round 2's palette, not this sprint's. Dropped by the council: "The code language label on highlighted blocks, and padding rows on code bands. The colours already say "code"." "Sideways scrolling, for code, tables and diagrams." The backlog entry, whole, as docs/backlog/carat/use_cases/docs/format_docs.rb.md held it:
  ## A fence's short name is never highlighted

  - Where: `carat/use_cases/docs/format_docs.rb` line 49, at the `quick-docs-styles` change, where the fence's word goes straight to `PluginSyntax#provider` as a filetype. Quality advisory in `quick-docs-styles`.
  - Why it matters: common fences such as `rb` (the parse test itself uses one), `sh`, or `bash` are never highlighted though a plugin tokenizes their filetype.
  - Fix outline: resolve a name that is not a filetype through `Filetype`'s extension table before asking for a provider, with a row in `test/adapters_hover.rb`.
  - Also: test/adapters_hover.rb
  - Category: editor
  - Added: 2026-11-09

## Task 11: Rules, images, footnotes, and the front matter row

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 11 (no backlog entry or queue line holds it)
- Heading: `reading-blocks`
- Where: carat/domain/markdown_text.rb:45 and :48 (RULE and ASCII_RULE, 20 cells), :789 (rule?), :982 (rule), :871 (an image's `!` skipped, its alt kept as plain text), :873 to :903 (the bracket and link reading a footnote reference goes through), :72 (parse, which reads a leading `---` block as a rule and text); test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: a thematic break draws a centred `──────` (6 cells, `------` under ascii) in the mark id with one blank row each side; `![alt](path)` draws the word `image` in the mark id, two cells, then the alt text in dim italic; a footnote reference `[^1]` draws a dim superscript `¹` (`¹²³…` by its order of first use, a name such as `[^note]` numbered the same way), and the notes (`[^1]: text`) collect at the end under a rule, each in dim after its number; front matter (a `---` line on line 1, up to the next `---` or `...` line) draws one dim row `⋯ front matter · N lines`, and its `title:` value stands in as the title when the file has no H1; an unclosed front matter reads as text; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 11: "Rule, images, footnotes, front matter row. Medium." Its rules: "Rule (`---`): a centred faint `──────` (6 cells), one blank row each side. Image: the faint word "image", two cells, then the alt text in dim italic. Footnote: the reference becomes a dim `¹`. Notes collect at the end, under a rule, in dim. Front matter: one dim row, `⋯ front matter · 6 lines`. A `title:` stands in for a missing H1." Dropped by the council: "A thematic break drawn as blank space only. It vanishes among the collapsed blank rows." "inline images and raw HTML. Each costs a lot for little information." The rule was part of `markdown-reading-e`'s earlier scope (task 1).

## Task 12: The reading winbar and status bar

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 17 (no backlog entry or queue line holds it)
- Heading: `reading-chrome`
- Where: carat/adapters/winbar.rb:33 (paint, the file name and the symbol spanning the cursor row); carat/adapters/status_bar.rb:88 (paint), :160 (collect), :319 (paint_file_name), :438 (file_name), :451 and :460 (percent_of and percent_word); carat/use_cases/docs/toggle_reading.rb:24 (TITLE, "[reading] " before the path); test/adapters_status_bar.rb, test/adapters_frame_presenter.rb, test/use_cases_toggle_reading.rb
- Accepted when: rows that fail before the fix: a reading view's winbar draws the file name (the path's last part) in fg, a faint `›`, then the section the cursor is in (the nearest heading at or above the cursor's row) in dim, the file name shown once; its status bar draws the mode pill, then `reading` in dim, then the position (Top, NN%, Bot, All) in dim at the right with one cell of right padding, and no file name, encoding, or line:column; the status bar is never cut at the right edge at 80 columns; a frame-presenter row draws the sample below in an 80 by 46 window and matches the mockup below cell for cell from the winbar row to the code block's last row, and its status bar row, the Flow section showing task 13's band in place of the drawing (sprint 3 draws it); `make test-one T=test/adapters_status_bar.rb`, `make test-one T=test/adapters_frame_presenter.rb`, and `make test-one T=test/use_cases_toggle_reading.rb` pass
- Entry: the reading council's sprint 1 task 17: "Chrome: the winbar section, the reading status bar. Small." Its rules: "Winbar: the file name in fg, a faint `›`, then the current section in dim. Status bar: the pill, "reading" in dim, and the position (Top, NN%, Bot, All) in dim. No file name, encoding or line:column. Cursor: block cursor on the cursor-line tint. No gutter, no numbers." The council's ranked problem: "The chrome speaks editor: the file name twice, "[reading]", utf-8 and line:column." Its mockup A, sample.md in an 80 by 46 reading window, start to end, the cursor on the title (the rows inside the fence, exactly as written; the Flow drawing is sprint 3's):

```text
 sample.md › Buffer guide

    Buffer guide

    carat keeps each open file in a buffer. This page shows how buffers,
    windows and tabs relate, with a code span, a link and a list.


    Quick facts

    •  A buffer holds the text of one file.
    •  A window shows one buffer; several windows can show the same one.
       ◦  Nested: closing a window never closes its buffer.
    •  Tabs hold layouts of windows.

    1. Open a file with <leader>ff.
    2. Split it with ^s.

       Tip: :ls lists every buffer, the current one marked.


    Commands

    Command   Does              Key
    ──────────────────────────────────────
    :e FILE   Opens a file      <leader>ff
    :bd       Closes a buffer   <leader>bd
    :ls       Lists buffers     none

    def line(n)
      @lines.fetch(n, "")
    end


    Flow

                         ╭────────────────── yes ───────────────────╮
                         │                                          ▼
  ╭───────────╮  ╭───────┴───────╮     ╭────────────────╮  ╭─────────────────╮
  │ Open file │─▶│ Already open? │─no─▶│ Read from disk │─▶│ Show its buffer │
  ╰───────────╯  ╰───────────────╯     ╰────────────────╯  ╰─────────────────╯

                                     ──────

    That is all for buffers.
 NORMAL   reading                                                           All 
```

Its legend: "Winbar: "sample.md" fg, `›` faint, "Buffer guide" dim, on bg. "Buffer guide" (row 3): fg bold, on the cursor-line tint, with the block cursor on "B". Paragraph: fg. "buffer" is fg bold, "code span" fg on raise, "link" fg underlined. "Quick facts", "Commands", "Flow": fg, two blank rows above each. `•` and `◦`: faint, with fg text. "1." and "2.": dim. `<leader>ff` and `^s`: fg on raise. Tip row: dim italic, with `:ls` on raise. Table: header dim, rule faint. The first-column cells and `<leader>ff`/`<leader>bd` are fg on raise; the other cells are fg. Code rows: a raise band across columns 2 to 77. `def` and `end` are kw, `line` and `fetch` are fn, `@lines` is ivar, `""` is str, and the rest is fg. No label, because the block is highlighted. Diagram: boxes, lines, `╭╮┴`: faint. `▶` and `▼`: dim. Labels: fg. "yes" and "no": dim. It spans columns 2 to 77 (W−4). Rule: faint, centred. Last text row: fg. Status bar on the panel: the NORMAL pill in clay (the only clay on screen), then "reading" and "All" in dim, with one cell of right padding." The pill keeps today's colour until Glass warm round 2. The sample's source, the planner's reading of the mockup (the test may adjust the source, never the rows):

```text
# Buffer guide

carat keeps each open file in a **buffer**. This page shows how buffers, windows and tabs relate, with a `code span`, a [link](#quick-facts) and a list.

## Quick facts

- A buffer holds the text of one file.
- A window shows one buffer; several windows can show the same one.
  - Nested: closing a window never closes its buffer.
- Tabs hold layouts of windows.

1. Open a file with `<leader>ff`.
2. Split it with `^s`.

> [!TIP]
> `:ls` lists every buffer, the current one marked.

## Commands

| Command | Does | Key |
| --- | --- | --- |
| `:e FILE` | Opens a file | `<leader>ff` |
| `:bd` | Closes a buffer | `<leader>bd` |
| `:ls` | Lists buffers | none |

~~~ruby
def line(n)
  @lines.fetch(n, "")
end
~~~

## Flow

~~~mermaid
flowchart LR
  open[Open file] --> already{Already open?}
  already -- yes --> show[Show its buffer]
  already -- no --> read[Read from disk]
  read --> show
~~~

---

That is all for buffers.
```

## Task 13: A mermaid fence shows as a band labelled "diagram · not drawn"

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 18 (no backlog entry or queue line holds it)
- Heading: `reading-diagram-placeholder`
- Where: carat/domain/markdown_text.rb:94 to :101 (a fence line toggling code and reading its language), :712 (fence_syntax); task 10's band and label; test/domain_markdown_text.rb
- Accepted when: test/domain_markdown_text.rb rows that fail before the fix: a fence whose language is `mermaid` draws its source as task 10's code band, labelled `diagram · not drawn` in the mark id at the band's top right instead of its fence name, its source never highlighted; any other mermaid-looking text in a fence of another language stays a plain code block; the raw buffer keeps the source unchanged; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the reading council's sprint 1 task 18: "Mermaid placeholder: the `diagram · not drawn` band label. Small." Its Mermaid fallback rule: "other types, parse errors, too-wide drawings and cap trips all show the source as a code band labelled `diagram · not drawn` (or `diagram · gantt`). The reason shows in the status bar only while the cursor is in the block. No red, no popup, no sideways scroll." "The raw buffer always keeps the source." The reason in the status bar and the drawing are sprint 3's. The council's ranked problem: "Mermaid shows as dim raw source in a box with no label. It is harder to read than the raw buffer."
