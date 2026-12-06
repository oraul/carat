# carat's look: Glass warm

carat is for a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs, and long code; every look decision is judged by that day.

This is the one binding description of how carat looks. Every UI change reads it and follows it; a change that must depart from it edits this file first, through a proposal. It is written from the user's decided design: the look, R1 to R7, accepted "All yes" on 2026-11-18, with the Glass warm rules and the element notes that came with it, and from the AI's round only the marks that belong to the AI. Where `tmp/briefs/ui-polish.md` (the early council notes) or any older text disagrees, this file wins: float titles sit on the left of the top border, not centered; no diamond marks the focused float or the active tab.

Glass warm means: calm, readable, warm, carat's own personality, never a copy of another editor. The theme names are `carat-dark` and `carat-light`, the warm palettes, and `carat-blue`, the blue palettes kept as a theme; section 3 gives their values. Section 7 lists where shipped code still differs and the queued item that closes each gap. Keys are in Vim notation; the screens draw `⏎` for `<CR>`, `␣` for `<leader>`, and `^X` for `<C-x>`.

## 1. The rules

- One cell of padding. Every surface keeps one cell of space inside its edges: tabs, tree rows, gutter, floats, status bar, winbar. Text never touches a border or the screen edge.
- Edges by background. Two surfaces meet where their backgrounds change (the sidebar is darker than the editor), with no glyph. A line is drawn only between two windows of the same color, in the quiet BORDER tone. Where the terminal cannot show the background change (NO_COLOR, and 16 colors, which have no darker background that keeps every text color readable), the sidebar's edge keeps the line.
- Quiet frames. A float has rounded corners `╭╮╰╯` in BORDER, a tone quieter than its text; its title sits on the left of the top border with a dim count (`Files 2069`); the keys that matter sit in the bottom border; a query lives inside the float, on its first row, never on the command line. Panes inside one frame are joined by `├ ┤ ┬ ┴`. Heavy `┃` is only a scrollbar thumb. No double lines, no shadows.
- Alignment. Numbers are right-aligned; the sign column is always present, so text never shifts; two cells separate the gutter and the code; git letters and keycaps are right-aligned in the last cells.
- Hierarchy by tone. Bright, dim, and faint carry importance. Bold is only for the one thing that leads (the file name, the position, the selected row); strong text is bold on reading surfaces as content emphasis, not chrome, so the one-bold rule still holds for chrome. A long name ends in a dim `…`.
- One meaning per mark. Section 4 is the table. A mark never says two things; a glyph before a name is what it is (its file type), a dot after a name is its state.
- Spacing. One cell of padding inside every surface. Two cells between a pill and the next group, between a label and its detail, and between the gutter and the code; three cells between independent groups. No padding rows in lists or floats; blank rows only in reading surfaces (the start screen, the markdown view, between hover blocks). A float keeps one cell from the screen edge and never covers the cursor row.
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
| `↪` | A wrapped row; also wrapped code rows on reading surfaces | Faint |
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

The element notes of the decided design, for a change that touches one.

- Start screen. The gem is drawn with `▀`, two colored halves per cell, from a small table in Ruby; no image. The sparkle is clay; the six-step reveal stays; the version is dim; the hints sit in two columns; the triangles stay at 16 colors.
- Editor and explorer. The explorer is 36 columns by default and sits on a darker panel, with no line beside it. The tree shows what is on disk; the git panel lists deletions, so a deleted file is no row of the tree. Rows keep one cell of padding, long names end in `…`, tree guides are faint, the current row is a full-width highlight with the clay `▎`, and git state is right-aligned. The tab row heads the explorer's column with the project and branch.
- Tab row. The open file always has a tab (`option.showtabline` may hide the row itself), the active tab takes the editor's background, the modified `●` follows the name.
- Gutter. A sign column that is always there, the line number right-aligned and faint (the cursor's bold; relative mode brightens every fifth), then two cells before the code. The cursor line runs from column 0 across the gutter in the focused window only; a selection wins over it.
- Winbar. The path and the symbol, separators dimmed, the file bright when focused, dim when not; the lower window's winbar is the edge of a horizontal split.
- Status bar. The file name and the position lead; folder, branch, server, type, and encoding step back in PANEL_DIM; zero counts are hidden; warnings show `▲`; groups are three cells apart with no separator glyphs; the server state is its name: dim when ready, with a dim `…` after it while it starts, and `✖` and the name in bold red when it failed, no coloured dot.
- Finder. One frame holds the query row, the list, and the preview (the query row is the float's first text row today, the prompt `> ` and the typed text with the bar cursor in it, the command-line row blank, and the palette and every picker take the same row and the `Name N/M` title), joined by `┬` and `┴`, titled on the left with the file count (`Files 2069`), with `⏎ open ^s split ^v vsplit ^t tab` in the bottom border. Rows: the folder dim, the file name bright, the matched letters clay, the selected row marked as in section 5. The screen behind is dimmed. The grep preview marks its matched line with the bar alone: `▎` in clay and bold on the float, the text unfilled, since the preview is no list and a fill would read as a second selected row; under NO_COLOR the bar is the plain glyph.
- Key hints. Docked at the bottom above the status bar, four columns, titled `␣ leader` on the left with `⌫ back Esc close` in the border; groups (`+files`) in clay, single actions in plain text, short labels; pending keys show dim at the right of the command line. Two key styles: bold when the surface waits for that key, plain when it is only available.
- Messages and prompts. A confirmation shows the destructive verb in bold red, `y` and `n` in clay, nothing preselected, Enter alone meaning no. The command line prompt is dim in column 1 with a bar cursor; the match count and pending keys are dim at the right.
- Vertical marks. Reduce to the guide `┊`, scope and splits `│`, and the row `▎`.
- Reading view. A page, not a buffer: a centred measure of 72 columns with a left margin of whole cells (figures may grow to the window less 4), the tone ladder (the text in its own tone, the title and the headings H1 to H3 bold, since heading bold is content emphasis, as strong text is, and no chrome, minor headings, quotes, and struck text dim, bullets, rules, and labels faint, a code span and a code band on the raise), no boxes (no frame around code, a table, or a quote, no bar, no underline under a heading), tables drawn adaptive-ruler (a column of single words kept whole and never cut, the other columns wrapping at no less than 20 cells, at the measure or at the figure width or else as records at the measure; the header dim, bold only at 16 colours, one faint rule exactly as wide as the table and no other line; a blank row between rows that wrap, else after every fifth row of a body of more than ten rows, and one blank row before and after every table), one rhythm of blank rows (two above H1 and H2, one above H3 and every other block, none below H3, a band with one before and after), a code band from two cells left of the margin to the measure or its widest row with the code at the margin, nothing drawn past the measure but a figure, ordered lists in one text column, links underlined and strong text bold as sections 1 and R6 say, and the reading winbar and status bar (the file name, a faint separator, and the section, the title before the first heading and a long section cut from the left with a dim `…`, one blank row under the winbar; the pill, `reading`, and the position), jumps by heading landing the heading on the window's third row in place of the editor's. The tones are the palette's roles as they are; the keyword colour is not part of this view.
