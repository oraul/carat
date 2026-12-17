# carat's look: Glass warm

carat is for a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs, and long code; every look decision is judged by that day.

This is the one binding description of how carat looks. Every UI change reads it and follows it; a change that must depart from it edits this file first, through a proposal. It is written from the user's decided design: the look, R1 to R7, accepted "All yes" on 2026-11-18, with the Glass warm rules and the element notes that came with it, and from the AI's round only the marks that belong to the AI. Where `tmp/briefs/ui-polish.md` (the early council notes) or any older text disagrees, this file wins: float titles sit on the left of the top border, not centered; no diamond marks the focused float or the active tab.

Glass warm means: calm, readable, warm, carat's own personality, never a copy of another editor. The theme names are `carat-dark` and `carat-light`, the warm palettes, and `carat-blue`, the blue palettes kept as a theme; section 3 gives their values. Section 7 lists where shipped code still differs and the queued item that closes each gap. Keys are in Vim notation; the screens draw `⏎` for `<CR>`, `␣` for `<leader>`, and `^X` for `<C-x>`.

## 1. The rules

- One cell of padding. Every surface keeps one cell of space inside its edges: tabs, tree rows, gutter, floats, status bar, winbar. Text never touches a border or the screen edge.
- Edges by background. Two surfaces meet where their backgrounds change (the sidebar is darker than the editor), with no glyph. A line is drawn only between two windows of the same color, in the quiet BORDER tone. Where the terminal cannot show the background change (NO_COLOR, and 16 colors, which have no darker background that keeps every text color readable), the sidebar's edge keeps the line.
- Quiet frames. A float has rounded corners `╭╮╰╯` in BORDER, a tone quieter than its text; its title sits on the left of the top border with a dim count (`Files 2069`); the keys that matter sit in the bottom border; a query lives inside the float, on its first row, never on the command line. Panes inside one frame are joined by `├ ┤ ┬ ┴`. Heavy `┃` is only a scrollbar thumb. No double lines. The one shadow is the depth step under a modal float (the finder, grep, the palette, and the pick lists): one column to its right and one row below it, drawn in SHADOW_FG on SHADOW, the float one column narrower and one row shorter, so float and step keep one free cell on each side. No other float has a step: not the completion, a hover, the key hints, or a notice; the step is off at 16 colours and under NO_COLOR, and never animated. Where the step is not drawn (16 colours, NO_COLOR), the float takes its cells back.
- Alignment. Numbers are right-aligned; the sign column is always present, so text never shifts; two cells separate the gutter and the code, which starts at x+6 in every window; git letters and keycaps are right-aligned in the last cells. Every column is set by the grid of section 9.
- Hierarchy by tone. Bright, dim, and faint carry importance. Bold is only for the one thing that leads (the file name, the position, the selected row); strong text is bold on reading surfaces as content emphasis, not chrome, so the one-bold rule still holds for chrome. A long name ends in a dim `…`.
- One meaning per mark. Section 4 is the table. A mark never says two things; a glyph before a name is what it is (its file type), a dot after a name is its state.
- Spacing. One cell of padding inside every surface. Two cells between a pill and the next group, between a label and its detail, and between the gutter and the code; three cells between independent groups, as the spacing scale of section 9 sets. No padding rows in lists or floats; blank rows only in reading surfaces (the start screen, the markdown view, between hover blocks). A float keeps one cell from the screen edge and never covers the cursor row.
- Surfaces, back to front. The editor (BG); panels (row 0, sidebars, the bottom panel); the status bar and keycaps (PANEL); floats (FLOAT); and, behind a modal float, the dimmed backdrop. Modal floats (finder, palette, pick lists) dim the screen behind them; non-modal ones (completion, hover, hints, notifications) do not.
- Focus. The focused window shows the cursor line across the gutter, the cursor's number bold, and its winbar file name bright. An unfocused window loses the cursor line; its code is never dimmed, since windows are read side by side. In a reading view the cursor line covers every row of the cursor's table row, record, or code line, so a row that wraps reads as one; at 16 colours, where the cursor line is an underline, it stays on the cursor's row.
- Motion. None, except the start screen's gem reveal and a 4 fps spinner in its own status cell; reduced motion freezes both. The spinner's frames are the braille dots `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏`, and `|/-\` under `option.icons ascii` and `NO_COLOR`; with `option.reducedmotion` the cell holds the first frame. The segment shows only after the work has run 0.3 seconds and stays 0.5 seconds after the work ends, so work that comes and goes on every buffer switch never blinks.
- Cursor and pills. The cursor is the main mode signal (steady block in normal, visual, and operator-pending; bar in insert, the command line, and every prompt; underline in replace; no blink); the mode pill is the second: NORMAL is the quiet pill; a filled pill means another mode, and the pills differ in lightness as well as hue.

## 2. Decisions R1 to R7

- R1, background. carat paints its theme background and picks `carat-dark` or `carat-light` from the background the terminal reports (OSC 11); `carat-dark` when it reports none.
- R2, padding. One cell sideways now; responsive padding later, as its own change.
- R3, the AI's mark. A gold `✦` means the AI: its shape and place, not its color. Types and warnings keep yellow; search stops being gold. The AI round narrows it: `✦` and `◈` are the AI's only, and `◇` is any suggestion.
- R4, search. A soft tint on every match with the text keeping its own color, a strong bold current match, and the count `[3/12]` at the right of the command line, drawn so far in the reading view, which also never finds the margin or a wrap mark. Incremental search looks the same while typing.
- R5, sign column. Always on, one cell (`option.signcolumn yes`); git and diagnostics share it, the most important wins: error, review, warning, AI, info, suggestion, git.
- R6, diagnostic messages. After the code, on the cursor line only, dim and cut with `…`; other lines get the sign and a plain underline (errors and warnings only; curly and colored underlines are not reliable in the macOS terminal); links are underlined on reading surfaces only, where no diagnostic is drawn, the plain underline meaning a diagnostic everywhere else.
- R7, order. Foundation and defects first, then the elements seen on every keystroke, then floats, lists, and screens; the queues in `docs/queue-feature.md` and `docs/queue-backlog.md` carry the order.

## 3. Color roles

Accents carry meaning only: clay is "this one", green is added or insert, cyan is changed or a query, red is error or delete, yellow is warning, purple is visual. Red never fills; an error is a red glyph, a bold red code, and normal text. The mode pills are fixed at 9 cells: INSERT green, VISUAL purple, REPLACE red, COMMAND and the pickers that take a query cyan, and NORMAL the quiet one, a warm fill with no hue. NORMAL is the quiet pill; a filled pill means another mode.

`carat-dark` and `carat-light` are the Glass warm palettes: a warm near-black and a warm paper, the text one step down from white (`#ded6ca` on dark) so a long day does not glare. The terminal's report picks one of them (R1). `carat-blue` is today's blue palettes kept as a theme, its dark and its light variant picked by the same report; `option.theme carat-blue` selects it, and the other themes keep their own values.

The roles of the two Glass warm palettes, with the values each takes:

| Role | carat-dark | carat-light | Used for |
| --- | --- | --- | --- |
| BG | `#1f1c19` | `#f8f4ee` | The editor |
| FG | `#ded6ca` | `#2e2925` | Code text; tab names, raw text, and the status bar text take the same value |
| DIM | `#a89f92` | `#6b6157` | Quiet text, file icons |
| FAINT | `#7a7166` | `#8a8075` | Line numbers, folder icons, labels |
| MARK | `#d97757` | `#a94f2c` | Clay: the bar of a selected row, the matched letters, the start screen's sparkle |
| PILL | `#3d322b` | `#dec5b1` | The quiet NORMAL pill |
| SELECTION | `#3d322b` | `#dec5b1` | The visual selection, the current list row |
| PANEL | `#2e2925` | `#e8e1d6` | The status bar and keycaps |
| FLOAT | `#2a2622` | `#fffdf9` | Floats |
| RAISE | `#2f2b27` | `#eae3d8` | The ground of a code span |
| RAISE_FLOAT | `#393530` | `#eae3d8` | The same ground inside a float |
| BAND | `#2a2622` | `#f2ede5` | The reading view's code band |
| RAW_FG | `#ded6ca` | `#2e2925` | The text of a code span |
| SHADOW | `#13110f` | `#e4dcd1` | The depth step under a modal float |
| SHADOW_FG | `#3a332d` | `#c9bdad` | The glyph drawn on the depth step |
| GUIDE | `#3b352f` | `#e4ddd2` | Indent guides, whitespace marks, the dimmed backdrop text |
| GUIDE_SCOPE | `#5a5148` | `#c9bdad` | The cursor's indent block |
| BORDER | `#55493f`, 1.72:1 on floats | `#d2c6b6`, 1.65:1 on floats | Float frames, splits, joints; exempt from the 3:1 test like the guides |
| PANEL_DIM | `#b3a99b`, 6.21:1 | `#5f564c`, 5.53:1 | Quiet status bar text |
| SEARCH | `#5e4829` | `#f4dfa4` | Every match; the bold current match carries the strong fill |
| Sidebar | `#181613` | `#efe9df` | A visible step to the editor, in daylight too |
| Panel pin at 256 colors | index 233 | index 255 | Keeps the edge between the sidebar and the editor |

Contrast targets, measured at 24 bits: code text 11.77:1 on dark and 13.13:1 on light; text on the selection and the pill 8.63:1 and 8.72:1; quiet text (PANEL_DIM) at least 4.5:1, measured at 6.21:1 and 5.53:1; the guides and BORDER are exempt from 3:1 because they are meant to be quiet. At 16 colors a pair is chosen for contrast first (reverse where a fill would vanish), and at 256 colors the sidebar and the editor must stay two colors.

Open questions, each to be settled by its own queued change with a measured value (`light-theme-contrast`, the queue's pool item 13), both about carat-blue's light variant, which keeps today's values:

- Light BORDER: `#c9cdd9` holds only 1.37 to 1.41:1 on the light floats and may need to be darker.
- Light SEARCH: `#f7e3a1` is 1.23:1 against the light background and the bold current match carries it; a stronger value may be needed.

## 4. Glyphs

One meaning per glyph. The AI owns `✦` and `◈`; nothing else uses them.

| Glyph | Meaning | Rule |
| --- | --- | --- |
| `✦` | The AI: insights, the status bar while a request waits, the file segment while the panel has focus (`✦ AI`) | AI only; shape and place, not color |
| `◈` | The AI | AI only; no icon holds it |
| `◇` | Any suggestion, language-server hints included | |
| `✖` | Error | Shape first; the status bar's counts and the sign cell both read `✖ ▲ ◆ ◇` (error, warning, information, hint) |
| `▲` | Warning | Not `⚠`, which can turn into an emoji on the Mac; in a sign, a count, or a callout, never an arrowhead |
| `◆` | Information | No other icon holds it |
| `▎` clay | This row: the selected row of every list | Full-width selection fill, bold label; the git signs also use the bar, on the sign column, a surface that is no list and in green or cyan (below) |
| `│` solid | The cursor's indent block (GUIDE_SCOPE); a split between two windows of one color (BORDER), in the style of `option.winborder` (`║` under `double`, `|` under ascii); the lifeline of a drawing, dim | Never a row mark: a drawing's line, never the mark of a row |
| `┊` | An indent guide (GUIDE) | Faint everywhere |
| `┃` | A scrollbar thumb | Nothing else is heavy |
| `●` after a name | State: a tab's modified mark, the AI | After the label |
| `◊ ¶ ≡ $ ↦ •` before a name | Type: the explorer's file icon (`◊` Ruby, `¶` Markdown, `≡` data, `$` shell, `↦` symlink, `•` the rest), dim, a folder's `▸ ▾` faint | Before the label; no coloured type dot, the glyph carries the type; a tab has no type icon |
| `M A ? D` | Git state, right-aligned: M cyan, A green, ? dim, D red; a folder with changes shows a cyan dot | |
| `▎` green, `╏` cyan, `▁▔` red | Git signs in the sign column: added, changed, deleted | A diagnostic glyph wins the cell; `▁` is a deletion below the line above it, `▔` one at the top of the file, drawn on the first line; the changed `╏` differs from the added `▎` by shape and from the indent guide `┊` by weight; the added `▎` is the selected row's bar in another surface and color (below) |
| `▸` `▾` | A fold's closed gap; the chevrons of the tree: collapsed or expanded, one meaning | Faint |
| `⋯` | A closed fold's count (`⋯ 12 lines`, dim), and the front-matter row's count (`⋯ front matter · 6 lines`, dim) | The front-matter row is a count as the closed fold's is |
| `›` | A separator in the winbar (faint), the lead of a query, the user's words in the AI panel (clay) | Never a selection mark |
| `…` | Cut text, dim; a slow request while loading: the status bar's progress reads its label, a dim `…`, and one spinner cell (`...` and `|/-\` in ascii) | The spinner's frames are in section 1, Motion |
| `↪` | A wrapped row; also wrapped code rows on reading surfaces and wrapped preview rows | Faint |
| `→` `·` `␣` | Whitespace marks, off by default; `→` is no icon's (the symlink is `↦`) | GUIDE |
| `·` | The separator of a reading label such as `diagram · not drawn`, faint | Beside the whitespace mark, which is off by default, in the same glyph and another place: a label's, never a row's |
| `⌫` | Back, in the key hints' border | |
| `•` | A bullet of a list on a reading surface | Drawn in the faint tone; a nested level takes `◦` |
| `◦` | A level-2 bullet, the bullet of a nested list on a reading surface | Drawn in the faint tone |
| `○` | An open task of a task list on a reading surface | Drawn in the faint tone |
| `✓` | A done task of a task list on a reading surface | Drawn in the dim tone, so a finished item recedes |
| `¹` | A footnote reference, in the superscript digits `¹²³⁴⁵⁶⁷⁸⁹⁰`, and the number of its note | Drawn in the dim tone |
| `──────` | The 6-cell rule: a thematic break on a reading surface | Drawn in the faint tone, centred in the measure; never a frame or an underline |
| `╭╮╰╯` | The corners of a float's frame (BORDER), and of the rounded nodes and block frames of a drawing | A drawing's nodes and block frames are drawn only inside a drawing, in the faint tone |
| `─` `│` | The solid lines of a drawing | Drawn only inside a drawing, dim; `│` is never a row mark, as its row says |
| `┄` `┆` | The dotted lines and replies of a drawing | Drawn only inside a drawing, dim |
| `▶◀▲▼` | The arrowheads of a drawing | Drawn in dim, only inside a drawing: an arrowhead beside the warning `▲`, which is drawn in a sign, a count, or a callout and never in a drawing |
| `▀` | The start screen's gem, two colored halves per cell | The sparkle is `✧`, in the accent; `✦` stays the AI's |

Completion kinds are letters, the same in the unicode and ascii sets, so the kind icons share no mark with the table above. The glyph audit settled each clash with one meaning:

- `◆` is information alone; the constant kind is `K`.
- `◈` is the AI's alone; the ruby icon is `◊` and the class kind is `C`.
- `▸` is the closed folder alone; the property kind is `p`.
- `◇` is a hint alone, and `≡` is data alone (JSON, TOML, and YAML); no icon holds `▣`; the keyword kind is `k` and the module kind `M`.
- `•` is the plain file, the Makefile, and the C file: one meaning, a file with no glyph of its own; the shell is `$`, the one unicode icon that is ascii, with no emoji form.
- `→` is the whitespace mark alone; the symlink is `↦`.
- `+` in the ascii set is the added sign alone; the closed folder is `>`, ahead `^`, and behind `v`.
- `▎` is the selected row's bar in a list and the added sign in the sign column, two surfaces that never share a cell, told apart by color (clay, green); the sign column holds no list.
- `╏` is the changed sign alone, a shape apart from the added `▎`; `┃` is the scrollbar thumb alone, and no icon holds `┃`.

## 5. One accent

Clay marks "this one": a mark or a text color, never a fill, and the start screen is the one place it may be generous (the gem's sparkle). NORMAL is the quiet pill; a filled pill means another mode, in that mode's own color, never clay.

- The mode pill follows the mode: the quiet NORMAL, then a filled pill in the mode's color; a picker that takes a query uses cyan, like COMMAND, and the AI's marks stay the AI's.
- The active tab takes the editor's background; its name is followed by the modified `●` and it carries no type dot. Other tabs sit on the panel. An overflow shows a count.
- Tab-page numbers: the current one bold, the others dim, no fill.
- The sidebar head reads `carat · main` (the project and branch); with two views, the shown one is bright, not filled.
- The winbar: folders dim, `›` faint, the file bright (dim when the window is unfocused), the symbol last, cut from the left with `…`; the focused name is bright, not filled.
- The matching bracket is bold on the selection fill, with no accent color.
- A selected list row is the clay `▎`, the SELECTION fill, and a bold label; no row also takes a `>` or `›`.

## 6. Empty and loading states

An empty surface says one dim sentence and names one key (`Empty folder`, `no matches` with the key that leaves). A surface that is waiting shows a dim `…` after its label (`Reading…`); a slow request shows the dim `…`, never a progress bar, and the spinner lives in its own status cell. Nothing else fills the space: no art, no padding rows. A failure is the error rule of section 3: a red glyph, a bold red code, normal text.

## 7. Known drift

Where the shipped code differs from this file, and the item that closes it. A gap is added here when a change leaves one, and its row leaves in the change that closes it. One gap is open.

| Gap | Where | Closing item |
| --- | --- | --- |
| REPLACE shows no `-- REPLACE --` mode message on the command line, where the visual modes show theirs; the status bar's REPLACE pill is there | `carat/adapters/frame_presenter.rb`, paint_message | `frame-presenter-tidy` |

## 8. Elements

The element notes of the decided design, for a change that touches one. Every position and size here is set by the grid of section 9.

- Start screen. The gem is drawn with `▀`, two colored halves per cell, from a small table in Ruby; no image. The sparkle is clay; the six-step reveal stays; the version is dim; the hints sit in two columns, each key column at its widest key plus 2 and the block centred on the gem by floor, and no cursor is drawn while it shows; the triangles stay at 16 colors.
- Editor and explorer. The explorer is 36 columns at most, clamp(cols - 87, 24, 36), and sits on a darker panel, with no line beside it. The tree shows what is on disk; the git panel lists deletions, so a deleted file is no row of the tree. Rows keep one cell of padding, long names end in `…`, tree guides are faint, the cursor row is a full-width highlight with the clay `▎` (a folder's label regular, a file's bold), the current file keeps a bright name alone, and git state is right-aligned. The tab row heads the explorer's column with the project and branch.
- Tab row. The open file always has a tab (`option.showtabline` may hide the row itself), the active tab takes the editor's background, the modified `●` follows the name.
- Gutter. A sign column that is always there, the line number right-aligned and faint (the cursor's bold; relative mode brightens every fifth), then two cells before the code, which starts at x+6. The cursor line runs from column 0 across the gutter in the focused window only; a selection wins over it.
- Winbar. The path and the symbol, separators dimmed, the file bright when focused, dim when not; the lower window's winbar is the edge of a horizontal split.
- Status bar. The file name and the position lead; folder, branch, server, type, and the percent step back in PANEL_DIM; zero counts are hidden; warnings show `▲`; groups are three cells apart with no separator glyphs; a narrow bar drops its segments in one order: a plugin's segment, filetype, server name, branch, progress label, percent, counts, position, and the file is cut at the right edge (section 9); the server state is its name: dim when ready, with a dim `…` after it while it starts, and `✖` and the name in bold red when it failed, no coloured dot.
- Finder. One frame holds the query row, the list, and the preview (the query row is the float's first text row today, the prompt `> ` and the typed text with the bar cursor in it, the command-line row blank, and the palette and every picker take the same row and the `Name N/M` title), joined by `┬` and `┴`, titled on the left with the file count (`Files 2069`), with `⏎ open  ^s split  ^v vsplit  ^t tab` in the bottom border and `^d ^u page` in the preview's bottom border at j + 2 (after the list's keys when there is no preview). Rows: the folder dim, the file name bright, the matched letters clay, the selected row marked as in section 5. The screen behind is dimmed. Grep rows are columns, the colons dropped: the path padded to the widest path of the result set (at most a third of the list, cut from the left after a dim `…`), two cells, the line number right-aligned, two cells, the code with its leading blanks stripped, so the code stands at one column (paths at 5-18, numbers at 21-22, code at col 25 at 120); a line cut at the list's edge ends in a dim `…`. The grep preview marks its matched line with the bar alone: `▎` in clay and bold on the float, the text unfilled, since the preview is no list and a fill would read as a second selected row; under NO_COLOR the bar is the plain glyph.
- Paging keys. <C-d> and <C-u> move half a page (floor(rows / 2)) in every list: the finder's lists (files, grep, buffers, recent), the list keeping its own top so the highlight keeps its screen row.
- Key hints. Docked at the bottom above the status bar, in columns of floor((cols - 4)/n) cells (four, three under 100 columns), titled `␣ leader` on the left with `⌫ back  Esc close` in the border; groups (`+files`) in clay, single actions in plain text, short labels; pending keys show dim at the right of the command line. Two key styles: bold when the surface waits for that key, plain when it is only available.
- Messages and prompts. A confirmation shows the destructive verb in bold red, `y` and `n` in clay, nothing preselected, Enter alone meaning no. The command line prompt is dim in column 1 with a bar cursor; the match count and pending keys are dim at the right.
- Background tasks. Nothing in the chrome counts them. A background task that fails raises one error notification, `<task> failed: <first line of the reason>` (`A background task failed: ...` when it has no label), once per task until `:tasks` is opened and never twice with the same text; it is kept in `:messages`; a task whose own surface already reports its failure (a plugin task, the container list) raises none. `:tasks` lists the background work as a listing like `:messages` (col 1, the hit-enter prompt, plain text): record headers `Failed`, `Running`, `Slowest step` padded to the widest plus 2, the task label padded to the widest plus 2, a right-aligned age or duration (`2 min`, `0.4 s`, `212 ms`), 2 cells, the detail; the editor's idle work is never listed as running; an empty section is left out, and nothing at all reads `No background tasks` on the message row; `:tasks clear` forgets the failures and the slowest step.
- Vertical marks. Reduce to the guide `┊`, scope and splits `│`, and the row `▎`.
- Reading view. A page, not a buffer: a centred measure of 72 columns with a left margin of whole cells (figures may grow to the window less 4), the tone ladder (the text in its own tone, the title and the headings H1 to H3 bold, since heading bold is content emphasis, as strong text is, and no chrome, minor headings, quotes, and struck text dim, bullets, rules, and labels faint, a code span and a code band on the raise), no boxes (no frame around code, a table, or a quote, no bar, no underline under a heading), tables drawn adaptive-ruler (a column of single words kept whole and never cut, the other columns wrapping at no less than 20 cells, at the measure or at the figure width or else as records at the measure; the header dim, bold only at 16 colours, one faint rule exactly as wide as the table and no other line; a blank row between rows that wrap, else after every fifth row of a body of more than ten rows, and one blank row before and after every table), one rhythm of blank rows (two above H1 and H2, one above H3 and every other block, none below H3, a band with one before and after), a code band from two cells left of the margin to two cells past the measure, padded by one band row above and below and two cells on each side, the code at the margin and wrapped at the measure end with a faint mark; a band with one blank row before and after, nothing drawn past the measure but a figure, ordered lists in one text column, links underlined and strong text bold as sections 1 and R6 say, and the reading winbar and status bar (the file name, a faint separator, and the section, the title before the first heading and a long section cut from the left with a dim `…`, one blank row under the winbar; the pill, `reading`, and the position), jumps by heading landing the heading on the window's third row in place of the editor's. The tones are the palette's roles as they are; the keyword colour is not part of this view.

## 9. The grid

The binding layout rules of the Glass warm look: where every column, row, panel, float, and list sits, in cells. Rows and columns are 0-based; cols and rows are the terminal's size; x is a window's or panel's left column; the examples are at 80x24, 120x36, and 160x48. Sections 1 and 8 agree with it; a change that moves a mark edits this section first.

- Columns. col 0: marks and fills only, never text (the sign column, a left panel's bar, the start of the pill fill), 0 at every size. Chrome edge, col 1 at every size: tab label, winbar path (window x+1), sidebar head, explorer roots, pill label, command-line text and its info glyph. Number field: x+1 to x+d, d = max(3, digits), right-aligned (1-3). Code: x+d+3, two empty cells after the numbers, the sign column always there (6 at 80, 120, and 160). Code with the sidebar open: sidebar w = clamp(cols - 87, 24, 36) plus one edge cell, so code at 31 (49 cols) at 80, 40 (80 cols) at 120, 43 (117 cols) at 160. Status file: pill fill cols 0-8 (9 cells), two empty cells, file at 11. Last text column, cols - 2 (78, 118, 158): status end, pending keys, search count, right-panel letters, a cut message's ellipsis, float right borders. Free column, cols - 1 (79, 119, 159): fills only; code runs to its window's last column and is cut clean. Reading text: measure min(72, W - 4) from margin max(2, floor((W - 72)/2)), figures to W - 4: 4-75 at 80, 24-95 at 120, 44-115 at 160. Chrome on col 1 was chosen because it is the only edge that does not move when the line count passes 999 or a sidebar opens.
- Rows. Row 0 is the tab bar. The code area is rows 1 to rows - 3 (1-21, 1-33, 1-45). The status bar is at rows - 2 and the command line at rows - 1. Modal floats have their top border on row 2. The finder and grep have their bottom border on rows - 4, one dimmed code row free above and below the float. Key hints dock with their bottom border on rows - 3. Notifications have their top border on row 1.
- Side panels. Left panel (explorer): bar at x+0 (col 0), on the cursor row alone, with the selection fill from col 0 over the edge cell and the label bold on a file, regular on a folder, the icon and the letter losing their colour to it; the current file keeps only a bright name, while the cursor is elsewhere; text and head at x+1, tree step 2, a child's icon under its parent's name; state glyph on the last cell before the edge cell; the edge cell on the panel tone, the row fill covering it; width clamp(cols - 87, 24, 36) + 1: 25, 34, 37. Right panel (git): the edge cell x+0 (col 79 at 120) holds the bar, the fill covers it; text and head at x+1 (col 80); state glyph at cols - 2 (118), one coloured letter a row, col cols - 1 free; width by the same rule (25, 34, 37 with the edge). The rows sit under `Staged` and `Changes` headings in sentence case (dim, no bar, no fill, no entry), a group with no entry having none, and the cursor row is a list's selected row: the bar in the edge cell, the selection fill over the edge cell and the window, the label bold. Two panels: the code window keeps at least 46 cells, and a second panel that would break that takes the open one's slot (N3, a code bug in docs/deferred.md).
- Float inset, one rule for every float and pane. b is the left border, r the right. b+1 and r-1: padding, always empty, fills only; nothing coloured touches a border. b+2, the mark column: the title (corner, space, title), the bottom-border hints, the query prompt `>`, the selected row's bar, and the text itself in a float with no row marks (hover, blame, notifications, completion docs). b+4, the text column: in a float with row marks (finder, grep, palette, pick lists, completion), list text, query text, the empty sentence. j+2, j+4: a pane after a T joint at column j repeats the rule (preview title at j+2, preview text at j+4, for the finder and grep). r-2: last text cell; right-aligned keys and counts end here. Rows: no padding rows; the query is the first row; blank rows only between hover blocks; a code block sits on the text column, marked by its fill and not by an indent. The finder today is the model: border 1, title, prompt, bar and hints at 3, text at 5, joint 40, preview title 42, preview text 44.
- Placement. Finder, grep: w = cols - 2, left = 1, rows 2 to rows - 4 (1-78 rows 2-20 at 80x24; 1-118 rows 2-32 at 120x36; 1-158 rows 2-44 at 160x48; 1-198 rows 2-46 at 200x50). Palette, pick lists: w = min(cols - 2, 94), height to fit (1-78, 13-106, 33-126, rows 2-19). Hover, blame: b = anchor - 2, so the text starts on the cursor column; flip above when h > (rows - 3) - cursor row; 1 ≤ b, r ≤ cols - 2 (cursor (16,15) at 80x24: rows 6-15, cols 7-78; cursor (24,15) at 120x36: rows 14-23, cols 13-84; at 160x48 rows 25-34, cols 13-84). Completion: b = word - 6, bar b+2, kind b+4, label b+6 on the word; docs pane on the right only when 24 or more cells fit, as tall as the menu and sharing its right border, otherwise not drawn (word col 10 at 120: 4-50, docs joined). Notifications: one frame, right border cols - 2, w = min(widest + 4, 60, floor(cols/2)) (39-78, 59-118, 99-158). Key hints: columns of floor((cols - 4)/n) cells from col 3, n = 4 (3 under 100 columns): keys 3, 28, 53 rows 17-21 at 80; 3, 32, 61, 90 rows 29-33 at 120; 3, 42, 81, 120 rows 41-45 at 160.
- Spacing scale, in cells. 1 inside one unit: glyph and count (`✖ 1`), key and label in a border hint (`⏎ open`), bar and text. 2 between related items: pill and file, label and detail, gutter and code, list columns, hint and hint, key column and label, record header and value, position and `Top`. 3 between independent groups: status bar groups, reading-view table columns. Rows: 0 in lists and floats; 1 between blocks on reading surfaces; 2 above a later H1 or H2; 1 free code row around modal floats.
- List columns. One row shape for every list: bar, one space, an optional icon or kind letter and space, the label, 2 cells, the detail column, 2 cells, then a right-aligned key or letter ending at the last text column. A detail column starts 2 cells after the widest label of the whole result set, not the visible slice, so scrolling never moves a column. Finder and grep: the list is as wide as the widest path of the listing read when the picker opens, plus its mark, wL = clamp(P + 2, 36, min(I - 82, I/2)), I = cols - 10, so typing never moves the joint; the preview the rest, at least 80 text cells where the screen has them. Finder: path at b+4 (folder dim, name bright), cut from the left with a dim …, at a / when the tail still fits; preview at j+4, a grep preview's shared indent hidden. Grep: path at b+4, padded to the widest and cut from the left at a third of the list; 2 cells; line number right-aligned; 2 cells; code with leading whitespace stripped; colons dropped; when the code would get fewer than 16 cells the path column gives way first (at 120: path 5-15, numbers 18-20, code 23-38). Palette: description from 17 to the key column minus 2, the key column the widest key of the result set (17-99 at 120 when it is 2 cells); keys in carat notation (`␣gp`, 3 cells) right-aligned to the last text column (103 at 120); the selected id dim in the bottom border at b+2. Explorer: tree from col 1, step 2, letter or folder dot at the last cell before the edge. Completion: bar b+2, kind b+4, label b+6, detail 2 cells after the widest label. Key hints: key right-aligned in the widest key of its column, 2 cells, label. Git panel: path x+1, one letter column at cols - 2. Status counts: `✖ 1  ▲ 1  ◆ 1`. Reading tables: reading-nav task 7's fit (the measure first, the figure width W - 4 only when the measure fails, records at the measure), columns 3 apart.
- Centring and truncation. Centring: left = floor((W - w)/2) and top = floor((H - h)/2) over the code rows; the odd cell goes to the right and below. Names: a dim `…` on the column's last cell, with trailing spaces trimmed before it, and never in the free column; paths are cut from the left (winbar, finder, grep, git panel). Prose: notifications and messages wrap to 3 rows, then end in `…`. Code: cut clean at the window edge with no mark in a window the cursor can scroll (the editor, a diff window); in a preview, which cannot scroll, a line that runs past the last text cell wraps: each further row starts with a faint `↪` in the mark column and its text on the text column after the hang, min(indent, 24, room/2), breaking after the last space or `, ( .` within its last 16 cells, else at the last text cell; a preview first hides the indent its shown rows share, keeping its bar column and space (j+2, j+3), so its least indented row starts on j+4. Status bar drop order, first to go: a plugin's segment, filetype, server name (its glyph stays), branch (cut), progress label (the spinner cell stays), percent, counts, position; the file is cut at the right edge; the pill never goes.
- The reading view: "the measure first, W-4 only when the measure fails, records at the measure; the code band from max(2, margin-2) to min(W-3, margin + measure + 1), one fill row above and below the code, the code from band+2 to band end-2; every reading block ends at margin + measure - 1."
