# file-finder Specification

## Purpose
The file finder opens any file of the project by typing a few letters of its path: a fuzzy-filtered list over the project's files with a preview, opening the pick in the current window, a split, or a tab page.

## Requirements

### Requirement: Space f f and Ctrl-P open the finder
In normal mode `<leader>ff` and `<C-p>` SHALL open the finder: a bordered float titled `Files N/M` (N matching, M listed) SHALL show the query on its first row, the prompt `> ` and the typed text, where the cursor stands as a bar while the command-line row stays blank, and SHALL list the project's files below the working directory on the rows after it, the first highlighted with a leading `▎ `. The keys SHALL be default bindings of the plugin, which the configuration may replace.

#### Scenario: Space f f opens the finder
- **WHEN** the user presses `<Space>ff` in a project with three files
- **THEN** the mode is command-line, the float's first row reads `> `, the message row is blank, and the float titled `Files 3/3` lists the three paths after it, the first marked `▎ `

#### Scenario: Ctrl-P opens the finder
- **WHEN** the user presses `<C-p>` in normal mode
- **THEN** the finder opens as with `<Space>ff`

### Requirement: Typing filters the files best match first
Every change of the typed text SHALL filter the listed files again. The text is terms between spaces, and a file SHALL match when its relative path matches every term, in any order, ignoring ASCII case. A text with no term (empty, or only spaces) SHALL list every file in listing order. The highlight SHALL return to the first row. With no match the float SHALL read `No matches  Esc close`.

#### Scenario: Typing filters the files
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `bet`
- **THEN** the float is titled `Files 1/3` and lists only `lib/beta.rb`

#### Scenario: No file matches
- **WHEN** the user types a text no path matches
- **THEN** the float is titled `Files 0/M` and reads `No matches  Esc close`

#### Scenario: A query of spaces lists every file in listing order
- **WHEN** the user types only spaces
- **THEN** every file is listed in listing order

#### Scenario: Ten thousand files are listed and filtered
- **WHEN** the project holds 10,000 files and the user types two letters
- **THEN** the finder lists all 10,000 and shows the matches of the two letters

### Requirement: Matches are ranked best first
Matches SHALL be ordered best first. Every path that holds the term as a substring SHALL rank above every path that holds it only as runs. Among substring matches the order is: inside the file name starting at a segment or word, inside the file name elsewhere, in a directory starting at a segment or word, elsewhere. Among run matches fewer runs rank higher. With several terms a path ranks by its worst term, then by all its terms together. A shorter path breaks a tie, then the listing order.

#### Scenario: The file name match ranks first
- **WHEN** the finder lists `plugins/finder/x.rb` and `lib/plugin.rb` and the user types `plugin`
- **THEN** `lib/plugin.rb` is the first row

#### Scenario: A word start in the file name ranks above a middle byte of it
- **WHEN** the finder lists `lib/alpha.rb` and `lib/beta.rb` and the user types `a`
- **THEN** `lib/alpha.rb` is the first row

#### Scenario: A substring ranks above initials
- **WHEN** the finder lists `a/b.rb` and `x/zzabz/y.rb` and the user types `ab`
- **THEN** `x/zzabz/y.rb` is the first row

#### Scenario: Fewer runs rank above more
- **WHEN** the finder lists `a/b/c/x.rb` and `a/bc/x.rb` and the user types `abc`
- **THEN** `a/bc/x.rb` is the first row

#### Scenario: Explorer in a file name ranks above initials
- **WHEN** the finder lists `tools/explain_pl_or_err.sh`, `carat/plugins/explorer/plugin.rb`, and `test/editor_explorer.rb` and the user types `explorer`
- **THEN** the rows are `test/editor_explorer.rb`, `carat/plugins/explorer/plugin.rb`, and `tools/explain_pl_or_err.sh`

### Requirement: The listing respects the ignore list and the project's bounds
The finder SHALL never list nor enter an entry whose name is in `plugin.finder.ignore` (default `.git build tmp`). A symbolic link whose target, every link resolved, lies outside the working directory SHALL be skipped; a link to a directory SHALL never be entered; a link to a file inside the project SHALL be listed.

#### Scenario: Ignored directories are not listed
- **WHEN** the project holds `.git/HEAD`, `build/out.o`, and `a.rb`
- **THEN** the finder lists only `a.rb`

#### Scenario: A link leaving the project is skipped
- **WHEN** the project holds a link `out.rb` to a file outside the working directory and a link `in.rb` to a file inside it
- **THEN** the finder lists `in.rb` and not `out.rb`

#### Scenario: A linked directory is not entered
- **WHEN** the project holds a link `alias` to its own `lib` directory
- **THEN** the files of `lib` are listed once, under `lib/`

### Requirement: The highlight moves in the prompt
`<C-n>` and `<Down>` SHALL move the highlight one row down and `<C-p>` and `<Up>` one row up, stopping at the first and the last match.

#### Scenario: Ctrl-N and Ctrl-P move the highlight
- **WHEN** the finder lists three files and the user presses `<C-n><C-n><C-n><C-p>`
- **THEN** the second row is highlighted

### Requirement: A pick opens in the window, a split, a vertical split, or a tab page
`<CR>` SHALL close the finder and open the highlighted file in the editing window; `<C-x>` and `<C-s>` in a horizontal split of it, `<C-v>` in a vertical split, and `<C-t>` as a tab, as the next requirement says. The mode SHALL be normal afterwards and the floats gone. `<CR>` with no match SHALL keep the finder open on the typed text: the prompt with the same text, the float reading `No matches  Esc close`, and nothing opened, so a typo costs only the keys that fix it.

#### Scenario: Enter opens the file
- **WHEN** the user types `bet` and presses `<CR>`
- **THEN** the current buffer is `lib/beta.rb`, in the same window, in normal mode, and no float shows

#### Scenario: Ctrl-X opens it in a split
- **WHEN** the user presses `<C-x>` on a highlighted file
- **THEN** the window is split and the new, current window shows the file

#### Scenario: Ctrl-V opens it in a vertical split
- **WHEN** the user presses `<C-v>` on a highlighted file
- **THEN** the window is split side by side and the new, current window shows the file

#### Scenario: Ctrl-T opens it in a tab page
- **WHEN** `option.gt tabpages` is set and the user presses `<C-t>` on a highlighted file
- **THEN** a second tab page is current and shows the file

#### Scenario: Enter with no match opens nothing
- **WHEN** nothing matches and the user presses `<CR>`
- **THEN** no file is opened and the current buffer is unchanged

#### Scenario: Enter with no match keeps the finder open
- **WHEN** the user presses `<C-p>`, types `zzqx`, which no file matches, and presses `<CR>`
- **THEN** the mode is still command-line with the prompt reading `> zzqx`, the float reads `No matches  Esc close`, and the current buffer is unchanged

#### Scenario: The query is kept for a correction
- **WHEN** after `<C-p>zzqx<CR>` the user presses `<BS>` four times and types `bet`, then `<CR>`
- **THEN** the current buffer is `lib/beta.rb` and no float shows

### Requirement: Esc closes the finder
`<Esc>` in the prompt SHALL close the finder with its floats, return to normal mode, and open nothing.

#### Scenario: Esc closes the finder
- **WHEN** the finder is open and the user presses `<Esc>`
- **THEN** the mode is normal, no float shows, and the current buffer is unchanged

### Requirement: A wide screen previews the highlighted file
When the screen is at least 100 columns wide a second bordered float, right of the list and titled with the highlighted path, SHALL show the first rows of the highlighted file, following the highlight, its lines wrapping as a line of the preview does; a file that cannot be read SHALL show its message as the only row. A narrower screen SHALL show no preview. The grep picker's preview is its own requirement.

#### Scenario: A wide screen shows the preview
- **WHEN** the screen is 120 columns wide and the highlighted file is `lib/beta.rb` holding `b = 2`
- **THEN** a float titled `lib/beta.rb` shows `b = 2`

#### Scenario: A narrow screen shows no preview
- **WHEN** the screen is 80 columns wide and the finder opens
- **THEN** only the list float shows

### Requirement: The finder's boxes share an edge
The finder SHALL size its boxes from the float frame the host answers, so under every border style the list box starts one column from the screen's left edge, the list box alone ends one column before the screen's right edge, and with the preview the preview box ends one column before the screen's right edge and starts in the list box's last column under a drawn border, sharing its edge, and in the column after the list box under `option.winborder none`. The boxes SHALL never leave a column of the window under them between them.

#### Scenario: The finder boxes share an edge
- **WHEN** the screen is 120 columns wide under the shipped border and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 40 and the preview box columns 40 to 118, the one border in column 40 drawn `┬` on the top edge

#### Scenario: The finder boxes share an edge without a border
- **WHEN** the screen is 120 columns wide under `option.winborder none` and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 38 and the preview box columns 39 to 118, no column between them

### Requirement: Ctrl-T opens the pick as the tab the top row shows
`<C-t>` SHALL open the highlighted file as the explorer's `t` does: under `option.gt buffers` a buffer tab in the editing window, and under `option.gt tabpages` a new tab page. When no window of the tab page shows a file, it SHALL open the file as `<CR>` does, under either value, so no tab page is left without a file window.

#### Scenario: Ctrl-T opens a buffer tab
- **WHEN** `option.gt buffers` is set and the user presses `<C-t>` on a highlighted file
- **THEN** one tab page remains and its window, current, shows the file as a buffer tab

#### Scenario: Ctrl-T from a lone tree
- **WHEN** the explorer's file window was closed with `<C-w>c`, leaving only the tree, and the user presses `<C-t>` on a highlighted file, under `option.gt buffers` or `option.gt tabpages`
- **THEN** one tab page remains and its current window shows the file

### Requirement: Space f g opens the grep picker
In normal mode `<leader>fg` SHALL open the finder's content picker: the prompt `> ` and a bordered float titled `Grep L/N` (L matching lines, N lines stored, the one `Name N/M` form of every picker), reading `Type to search the files' lines` until text is typed. The key SHALL be a default binding of the plugin, which the configuration may replace, and the action SHALL be listed in the palette.

#### Scenario: Space f g opens the picker
- **WHEN** the user presses `<Space>fg`
- **THEN** the mode is command-line and a float titled `Grep 0/N` reads `Type to search the files' lines`

### Requirement: The picker reads the finder's files once and within bounds
The picker's files SHALL be the finder's listing, each read once when the picker opens. A file that cannot be read, holds a NUL byte, or is over the host's read limit SHALL add no line; every line of a file within the read limit SHALL be stored, a line SHALL be cut at the last character boundary at or under 400 bytes, and at most 400,000 lines SHALL be stored. Each key SHALL search the stored lines within the per-key bound of the requirement Each key searches a bounded number of lines.

#### Scenario: The picker stores only bounded lines of each file
- **WHEN** a file holds 1200 lines, a line holds 500 bytes, a line holds a multi-byte character the cut would split, or more than 400,000 lines are stored
- **THEN** all 1200 lines of the file are stored, the line is cut at a character boundary at or under 400 bytes, and the title marks the store cap with `+`

#### Scenario: A match past the 1000th line is found
- **WHEN** a file of 2000 lines holds the typed text only on line 1500 and the user presses Enter on its row
- **THEN** the row shows the file's path and line 1500, and the file opens with the cursor on line 1500

#### Scenario: A tree the size of this repository is searched whole
- **WHEN** the project holds 150,001 lines in files of at most 1000 lines each
- **THEN** every line is stored and the title's stored count has no `+`, a key checks 30,000 of them, and keys that extend the text continue through the rest

#### Scenario: Files that cannot be searched are left out
- **WHEN** the project holds a binary file, a file over the read limit, an empty file, and an ignored directory
- **THEN** none of them adds a line to the count or a row

### Requirement: Typing lists the matching lines best first
Every change of the typed text SHALL list again, among the stored lines the key checks within its per-key bound, the lines that hold every term of the text as a substring, in any order, ignoring ASCII case; the terms are the runs of bytes between spaces, and a text with no term lists nothing. Each row SHALL show the file's path, the line number, and the line's text, as the columns of the grep rows. With no match the float SHALL read `No matches  Esc close`. Letters that appear in order but not together SHALL NOT match.

#### Scenario: Typing lists the matching lines best first
- **WHEN** the user types `hello`
- **THEN** the rows run from the line holding it as a whole word on the shorter path to the lines on longer paths, equal paths in listing order

#### Scenario: Scattered letters do not match
- **WHEN** the user types `wrt` and no line holds those three bytes together
- **THEN** the float reads `No matches  Esc close`

#### Scenario: Two terms match in any order
- **WHEN** the user types `open explorer` or `explorer open` and a line reads `explorer open`
- **THEN** the line is listed for both, and a line holding only one of the terms is not listed

#### Scenario: Case is ignored in the query
- **WHEN** the user types `EXPLORER`
- **THEN** the same rows are listed as for `explorer`

#### Scenario: A query of only spaces lists nothing
- **WHEN** the user types spaces only
- **THEN** the float reads `Type to search the files' lines`

#### Scenario: No line matches
- **WHEN** the user types a text no line holds
- **THEN** the float reads `No matches  Esc close`

### Requirement: Rows are shown safely
A row SHALL show each control character, each bidirectional embedding, override, isolate, or mark (U+061C, U+200E, U+200F, U+202A to U+202E, U+2066 to U+2069), each zero-width character (U+200B to U+200D, U+FEFF), and the line and paragraph separators (U+2028, U+2029) as a space and each byte of invalid UTF-8 as a question mark, and a CRLF line SHALL show without its carriage return.

#### Scenario: Lines are shown safely
- **WHEN** a matching line holds an escape character, a bell, or the bytes FF and FE
- **THEN** the row holds spaces and question marks in their place

#### Scenario: Invisible format and separator characters show as spaces
- **WHEN** a matching line holds one of U+061C, U+200B to U+200F, U+2028 to U+202E, U+2066 to U+2069, or U+FEFF
- **THEN** the row holds a space in its place

### Requirement: Picking a row opens the file at its line and column
Enter SHALL open the highlighted row's file in the editing window, and the finder's split, vertical split, and tab keys SHALL open it in a horizontal split, a vertical split, or a tab, each with the cursor on the row's line and at the column, counted in characters, of the first byte of the first hit of the query's first term in the line. With no row Enter SHALL keep the prompt open, and Esc SHALL open nothing.

#### Scenario: Picking a row opens the file at its line and column
- **WHEN** the user types `x = 1` and presses Enter on a line `café x = 1`
- **THEN** that file is open with the cursor on its first line at column 5

#### Scenario: The column is the first byte of the first term's hit
- **WHEN** the user types `explorer` and picks a line `e x p l o r e r and later Explorer here`, or types `open explorer` and picks `explorer open`
- **THEN** the cursor is at column 26 of the first line, and at column 9 of the second

#### Scenario: The split, vertical split, and tab picks open at the line
- **WHEN** the user picks a row with the split, vertical split, or tab key
- **THEN** the file opens in a split, a vertical split, or a tab with the cursor on the row's line

### Requirement: Matching lines rank by whole words, then hits, then path
Rows SHALL list each matching file's best line before any file's second best line, then every file's second best line before any third, and so on. Within each such round, and among the lines of one file, rows SHALL rank by the terms found as a whole word, a term holding a word start before it and a word end after it, more such terms first; then by more hits of the terms in the line; then by a shorter path; then by listing order, so a file's lines of equal rank keep their line order.

#### Scenario: A whole-word hit ranks above a part-word hit
- **WHEN** the user types `explorer` and one line holds it as a whole word once while a line on a shorter path holds it three times inside longer words
- **THEN** the whole-word line is listed first

#### Scenario: A file with one hit is listed beside a file with more hits than the row cap
- **WHEN** one file holds 250 matching lines and a file on a longer path holds one
- **THEN** the second row is the one-hit file's line, ahead of the first file's second line

#### Scenario: Lines of equal rank keep their order in each file
- **WHEN** two files of equal path length each hold three lines of equal rank
- **THEN** the rows are the first lines of both files in listing order, then their second lines, then their third

### Requirement: Each key searches a bounded number of lines
A key SHALL check at most 30,000 stored lines from where its search starts. When the typed text only extends the previous one, every previous term found inside a new term, the key SHALL check again the lines the previous key matched and continue from the first line it did not check, within 30,000 lines less those it kept; any other text SHALL start again from the first stored line. While stored lines remain unchecked the title SHALL mark the counts of files and of matching lines with `+`.

#### Scenario: A key checks at most 30,000 lines
- **WHEN** the project holds 150,001 lines that all match and the user types `x`
- **THEN** 30,000 lines are checked and the title's counts of files and matching lines carry `+`, the stored count none

#### Scenario: An extended query continues the search
- **WHEN** the project holds 40,000 lines holding `ab` and, after them, one line holding `abc`, and the user types `a`, `b`, then `c`
- **THEN** after `c` the line holding `abc` is the one row and the title carries no `+`

#### Scenario: A backspace starts the search again
- **WHEN** the user then presses Backspace
- **THEN** the search starts from the first line, 30,000 lines are checked, and the counts carry `+`

### Requirement: A path matches a term as a substring or as runs at word starts
A path SHALL match a term in one of two ways and in no other: the term is a contiguous substring of the path, or it is at most four contiguous runs, in order, each run after the first starting at a segment or word start (the first byte, after `/`, `_`, `-`, `.`, or a space, or an uppercase letter after a lowercase one), as initials do. A run that starts inside a word SHALL NOT match.

#### Scenario: Initials match
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `la`
- **THEN** the float is titled `Files 1/3` and lists only `lib/alpha.rb`

#### Scenario: A run that starts mid-word does not match
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `ibh`
- **THEN** the float is titled `Files 0/3` and reads `No matches  Esc close`

#### Scenario: A scattered path is not listed
- **WHEN** the finder lists `ezzzxpzzzlzzzozzzrzzezrrr` and the user types `explorer`
- **THEN** that path is not listed

#### Scenario: Two terms match in any order
- **WHEN** the finder lists `lib/beta.rb` and the user types `beta lib` or `lib beta`
- **THEN** `lib/beta.rb` is listed, and a path that lacks one of the terms is not

#### Scenario: A multi-byte path matches by its bytes
- **WHEN** the finder lists `src/café.rb` and `src/cafe.rb` and the user types `café`
- **THEN** only `src/café.rb` is listed

#### Scenario: Case is ignored
- **WHEN** the finder lists `lib/beta.rb` and the user types `BET`
- **THEN** the float lists `lib/beta.rb`

### Requirement: The grep list is sized as the file finder's list
The grep list SHALL use the width and the place the file finder's list has beside its preview, and its preview the width and the place of the file finder's.

#### Scenario: The grep list is sized as the file finder's list
- **WHEN** the screen is 120 columns wide and the user types a query that matches a line
- **THEN** the list and the preview float have the width and the column of the file finder's list and preview, the joint on column 40

### Requirement: A wide screen previews the grep row's file around its line
When the screen is at least 100 columns wide the grep picker SHALL show a second bordered float beside its list, titled with the highlighted row's path, showing as many lines of that file as the float is high with the row's line in the middle, from the text the picker read when it opened and never from a new file read. The row's line SHALL start with the list's highlight mark `▎ ` and every other line with two spaces, each line less the indent its shown rows share: the smallest count of leading spaces over the shown lines that are not blank, hidden after the mark or the two spaces, so the bar stands on the joint plus 2, its space on the joint plus 3, and the least indented line starts on the joint plus 4, every other line keeping its indent past it; an empty line SHALL stay empty and not count, and the shared indent SHALL be taken again when the highlight moves to another line. Opening the row SHALL still go to its real line and column. A narrower screen SHALL show no preview.

#### Scenario: A wide screen previews the matched line
- **WHEN** the screen is 120 columns wide on 24 rows and the highlighted row is line 20 of a file of 40 lines
- **THEN** a float titled with the file's path shows lines 11 to 28 with line 20 marked

#### Scenario: A narrow screen shows no grep preview
- **WHEN** the screen is 99 columns wide and the user types a query that matches a line
- **THEN** only the list float shows

#### Scenario: The preview is built from the stored text
- **WHEN** a matched file changes on the disk after the picker opened and the highlight moves to its row
- **THEN** the preview shows the text the picker read when it opened

#### Scenario: A grep preview hides the indent its rows share
- **WHEN** the grep picker previews a window of lines each indented eight spaces or more, one of them empty
- **THEN** the hit's bar stands on the joint plus 2, its space on the joint plus 3, the least indented line's text starts on the joint plus 4, and the empty line stays empty

#### Scenario: A relative indent stays
- **WHEN** one line of that window is indented two spaces more than the others
- **THEN** its text starts on the joint plus 6, and a line cut at the last text cell is cut after the shift

#### Scenario: A preview with an unindented row shifts nothing
- **WHEN** a line of the window has no indent
- **THEN** every line shows as it is, the hit's text on the joint plus 12 when it is indented eight spaces

#### Scenario: The dedent follows the highlight
- **WHEN** the highlight moves to a hit whose window shares a different indent
- **THEN** the preview hides that indent, and the first hit's window hides its own again when the highlight returns

#### Scenario: Enter opens the hit at its real line and column
- **WHEN** the user presses Enter on a hit of an indented line
- **THEN** the file opens at that line and at the column of the first match, the hidden indent counted

### Requirement: The grep preview is centred and clamped at the file's ends
The preview window SHALL hold as many lines as fill the float's rows, the row's line placed so its first row is the one at the middle, the float's height divided by two, where the lines before it fill exactly that many rows and on the nearest row above it where they cannot (a line that wraps takes more than one row), moved to start at line 1 when that is lower, and to end at the file's last line when it would end later; a file with fewer rows SHALL show whole. A line the picker did not store because it is empty SHALL show as an empty line, the empty lines at the file's end included, and the window SHALL cover no line past the last the picker read of a file.

#### Scenario: The preview is centred on the matched line
- **WHEN** the highlighted row is line 50 of a file of 100 lines on a 24-row screen
- **THEN** the preview shows lines 41 to 58 with line 50 the tenth

#### Scenario: The preview is clamped at the file's start and end
- **WHEN** the highlighted row is line 3, or line 38 of 40, or line 1195 of a file of 1200 lines
- **THEN** the preview shows lines 1 to 18, 23 to 40, or 1183 to 1200

#### Scenario: The preview ends at the file's last line
- **WHEN** the highlighted row's file ends in empty lines after its last non-empty line
- **THEN** the preview shows those empty lines below it

#### Scenario: The grep preview centres the hit's first row
- **WHEN** the highlighted line runs 120 cells at 120 by 36, and in another file seven lines of 120 cells stand before it
- **THEN** the hit's first row, its bar on the joint plus 2, is the 15th row of the preview in both, its second row holds the rest after the mark, and the lines before it start on the first row

#### Scenario: The grep preview is clamped at the file's ends with wrapped rows
- **WHEN** the highlighted line is line 3, or line 58 of 60, and runs 120 cells
- **THEN** the preview starts on line 1 with the hit's first row the third, or ends on line 60 on its last row with the hit's first row the 25th

### Requirement: The grep preview follows the highlight and the query
The preview SHALL show the highlighted row's file and line after each move of the highlight and each change of the query, and while no row shows, with the empty query or a query that matches nothing, the preview pane SHALL stay open and empty, so the frame keeps its size.

#### Scenario: The preview follows the highlight and the query
- **WHEN** the highlight moves to a row of another file, or the query changes so another line is first
- **THEN** the preview shows that row's file around its line

#### Scenario: An empty result shows no preview
- **WHEN** the query matches no line
- **THEN** the list float and an empty preview float show, joined as with a match

### Requirement: The grep preview shows its text safely
Each preview line and the preview's title SHALL show each control character, each bidirectional and invisible format or separator character a row shows as a space, and each byte of invalid UTF-8 as a question mark, and a line over 400 bytes SHALL show cut at 400 bytes.

#### Scenario: The preview shows its text safely
- **WHEN** a previewed file holds an escape character, a bell, the bytes FF and FE, or U+202E, and a path holds a tab
- **THEN** the preview holds spaces and question marks in their place

### Requirement: The finder keeps its floats across keys
While the finder is open and its boxes keep their size, every key that changes the typed text or moves the highlight SHALL show the new rows and title in the same list float, and the new preview in the same preview float while a preview shows; the preview float SHALL stay open and empty while no row shows, and close only when the screen is too narrow for a preview, and a resize that changes a box SHALL open that float again at its new box.

#### Scenario: Typing keeps the list float
- **WHEN** the finder is open on an 80-column screen and the user types `bet` and three backspaces
- **THEN** the tab page holds one float, the list float the finder opened with, titled `Files 3/3`

#### Scenario: Moving the highlight keeps both floats
- **WHEN** the finder is open on a 120-column screen and the user presses `<C-n>`
- **THEN** the list and the preview are the floats the finder opened with, the preview titled `lib/alpha.rb`

#### Scenario: The preview closes and returns
- **WHEN** on a 120-column screen the user types `zzz`, then three backspaces
- **THEN** after `zzz` only the list float shows, and after the backspaces the list float is the one the finder opened with and a preview shows again

#### Scenario: A resize opens the floats at the new size
- **WHEN** the finder is open on a 120-column screen and the screen narrows to 80 columns
- **THEN** one list float shows, as wide as the list the finder opens on an 80-column screen

### Requirement: Space f b opens the buffer picker
In normal mode `<leader>fb` SHALL open the finder's picker over the listed file buffers, in the order `:ls` shows them, scratch and unnamed buffers left out: the prompt `> ` and a bordered float titled `Buffers N/M`. Typing, the highlight keys, the preview, Enter, the split, vertical split, and tab keys, and Esc SHALL work as in the file finder. The key SHALL be a default binding of the plugin, which the configuration may replace.

#### Scenario: Space f b lists the open buffers
- **WHEN** `lib/alpha.rb` and then `lib/beta.rb` are open and the user presses `<Space>fb`
- **THEN** the mode is command-line and a float titled `Buffers 2/2` lists `lib/alpha.rb` marked `▎ ` and `lib/beta.rb`

#### Scenario: The buffer picker filters and opens the pick
- **WHEN** the user types `alp` in the buffer picker and presses Enter
- **THEN** the float was titled `Buffers 1/2` and `lib/alpha.rb` is shown in normal mode

#### Scenario: Unnamed buffers are not listed
- **WHEN** `:new` opened an unnamed buffer beside `lib/alpha.rb` and the user presses `<Space>fb`
- **THEN** the float is titled `Buffers 1/1` and lists only `lib/alpha.rb`

#### Scenario: A deleted buffer leaves the buffer picker
- **WHEN** `lib/beta.rb` was deleted with `:bd` and the user presses `<Space>fb`
- **THEN** the float lists only `lib/alpha.rb`

### Requirement: Space f r opens the recent files picker
In normal mode `<leader>fr` SHALL open the finder's picker over the recent files, most recent first: every file shown in a window since the editor started and every file an earlier run kept, also after its buffer was deleted, at most 100, a file shown again moving to the top; the float SHALL be titled `Recent N/M` and work as the file finder does. The key SHALL be a default binding of the plugin.

#### Scenario: Space f r lists the recent files most recent first
- **WHEN** `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` were opened in that order and the user presses `<Space>fr`
- **THEN** a float titled `Recent 3/3` lists `docs/guide.md`, `lib/beta.rb`, and `lib/alpha.rb`

#### Scenario: A file shown again moves to the top
- **WHEN** after those three the user shows `lib/alpha.rb` again and presses `<Space>fr`
- **THEN** the float lists `lib/alpha.rb` first, then `docs/guide.md` and `lib/beta.rb`

#### Scenario: A deleted buffer stays recent
- **WHEN** `lib/beta.rb` was deleted with `:bd` and the user presses `<Space>fr`
- **THEN** the float still lists `lib/beta.rb`, and Enter on it opens it again

#### Scenario: The recent files survive a restart
- **WHEN** an editor opened `lib/alpha.rb` and `lib/beta.rb` and ended, and a new editor in the same directory opens `docs/guide.md` and the user presses `<Space>fr`
- **THEN** a float titled `Recent 3/3` lists `docs/guide.md`, `lib/beta.rb`, and `lib/alpha.rb`

### Requirement: Space f R resumes the last search
In normal mode `<leader>fR` SHALL reopen the last picker the finder closed, by Esc or by a pick, the file finder, the grep picker, the buffer picker, or the recent files picker, with its typed text on the prompt and its list read again and filtered by it, the highlight on the row it was on, or on the last row when fewer rows match. With no picker closed yet it SHALL show the message `No search to resume` and stay in normal mode.

#### Scenario: Space f R resumes the file finder after Esc
- **WHEN** the user typed `a` in the file finder, moved the highlight to the second row, pressed Esc, and then presses `<Space>fR`
- **THEN** the prompt reads `> a` and the float titled `Files 2/3` has `lib/beta.rb` marked

#### Scenario: Space f R resumes after a pick
- **WHEN** with `lib/beta.rb` open the user opened `lib/alpha.rb` from the buffer picker with `alp` and Enter, and then presses `<Space>fR`
- **THEN** the buffer picker opens again with the prompt `> alp` and the float titled `Buffers 1/2`

#### Scenario: Space f R resumes the grep picker
- **WHEN** the user typed `b` in the grep picker, pressed Esc, and then presses `<Space>fR`
- **THEN** the grep picker opens again with the prompt `> b` and lists the matching line of `lib/beta.rb`

#### Scenario: The resumed highlight is clamped
- **WHEN** the highlight was on the second row of the buffer picker, Esc closed it, `:bd` deleted that buffer, and the user presses `<Space>fR`
- **THEN** the float titled `Buffers 1/1` has its one row marked

#### Scenario: Nothing to resume
- **WHEN** no picker was closed yet and the user presses `<Space>fR`
- **THEN** the mode stays normal, no float opens, and the message reads `No search to resume`

### Requirement: The pickers are drawn in both carat themes and in ASCII
The buffer and recent files pickers SHALL be drawn as the file finder's float is: the same rows under `carat-dark` and `carat-light`, the edge in each theme's `FloatBorder` color and the title in its `FloatTitle` color, and under `option.icons ascii` the edge drawn with `+`, `-`, and `|`; the highlighted row SHALL keep its `▎ ` mark there.

#### Scenario: The buffer picker's rows in both themes
- **WHEN** the buffer picker lists two buffers under `option.theme carat-dark` and under `option.theme carat-light`
- **THEN** both frames show the same rows, the top edge holding the title `Buffers 2/2`, the edge cells in that theme's `FloatBorder` color and the title cells in its `FloatTitle` color

#### Scenario: The recent files picker's rows in ASCII
- **WHEN** `option.icons ascii` is set and the user presses `<Space>fr`
- **THEN** the float's top edge starts with `+`, holds `Recent` and runs in `-`, its sides are `|`, and its bottom edge is `+` and `-`

### Requirement: Ctrl-G switches between the file finder and the grep picker
While a picker's prompt is open, `<C-g>` SHALL close the picker and open the file finder when it was the grep picker, or the grep picker when it was the file finder, the buffer picker, or the recent files picker. The new picker SHALL show the text typed so far on its prompt, list its rows filtered by it, and highlight the first row. The key SHALL be one of the prompt's keys, which answer before the command-line keymap. No float of the closed picker SHALL remain.

#### Scenario: Ctrl-G switches the file finder to the grep picker
- **WHEN** the user typed `b` in the file finder and presses `<C-g>`
- **THEN** the prompt reads `> b` and the float is the grep picker's, listing the line of `lib/beta.rb`

#### Scenario: Ctrl-G switches the grep picker to the file finder
- **WHEN** the user typed `b` in the grep picker and presses `<C-g>`
- **THEN** the prompt reads `> b` and the float titled `Files 2/3` lists the files matching it

#### Scenario: Ctrl-G switches back and forth keeping the query
- **WHEN** the user typed `bet` in the file finder and presses `<C-g>` twice
- **THEN** the file finder is open on the prompt `> bet` with one float

#### Scenario: Ctrl-G with the empty prompt
- **WHEN** the user presses `<C-g>` in the file finder before typing
- **THEN** the grep picker opens on the empty prompt

#### Scenario: Ctrl-G from the buffer picker opens the grep picker
- **WHEN** the user typed `bet` in the buffer picker and presses `<C-g>`
- **THEN** the grep picker opens on the prompt `> bet`

#### Scenario: A switched picker is picked from as any other
- **WHEN** the user typed `bet`, pressed `<C-g>` twice, and presses Enter
- **THEN** `lib/beta.rb` opens in the editing window

#### Scenario: A switched picker is the one resumed
- **WHEN** the user typed `bet` in the file finder, pressed `<C-g>` and Esc, and presses `<Space>fR`
- **THEN** the grep picker opens again on the prompt `> bet`

### Requirement: Space f w greps the word under the cursor
In normal mode `<leader>fw` SHALL open the grep picker with the word under the cursor typed on its prompt, its rows filtered by it. The word SHALL be the run of ASCII letters, digits, underscores, and non-ASCII characters around the cursor's character column. With the cursor on no such character, or on a word that is not valid UTF-8, the grep picker SHALL open on the empty prompt. The key SHALL be a default binding of the plugin, which the configuration may replace.

#### Scenario: Space f w on a word opens the grep picker with it
- **WHEN** the cursor is on the `w` of `hello world` and the user presses `<Space>fw`
- **THEN** the grep picker opens on the prompt `> world` and lists the line

#### Scenario: Space f w takes the whole word
- **WHEN** the cursor is on the first character of `hello world` and the user presses `<Space>fw`
- **THEN** the prompt reads `> hello`

#### Scenario: Space f w on a multi-byte word
- **WHEN** the cursor is on the `é` of `café x` and the user presses `<Space>fw`
- **THEN** the prompt reads `> café`

#### Scenario: Space f w keeps underscores in the word
- **WHEN** the cursor is on `foo_bar baz` at its first character and the user presses `<Space>fw`
- **THEN** the prompt reads `> foo_bar`

#### Scenario: Space f w on a blank opens the grep picker empty
- **WHEN** the cursor is on the space of `hello world` and the user presses `<Space>fw`
- **THEN** the grep picker opens on the empty prompt

#### Scenario: Space f w in an empty buffer or on an empty line
- **WHEN** the buffer is empty, or the cursor is on an empty line, and the user presses `<Space>fw`
- **THEN** the grep picker opens on the empty prompt

#### Scenario: Space f w on the last character of the last line
- **WHEN** the cursor is on the last character of `hello world`, the last line, and the user presses `<Space>fw`
- **THEN** the prompt reads `> world`

#### Scenario: Ctrl-G after Space f w switches on the word
- **WHEN** the user pressed `<Space>fw` on `hello` and presses `<C-g>`
- **THEN** the file finder opens on the prompt `> hello`

### Requirement: The highlighted row is the sapphire bar, the selection fill, and a bold label
In every picker of the finder the highlighted row SHALL start with `▎ `, the others with two spaces, no row with `> `. It SHALL be drawn in the selection fill (`PmenuSel`), its `▎` in `PmenuMarkSel` and its label in `PmenuLabelSel`, the other rows in `Pmenu`, at every color depth, under `NO_COLOR`, under `option.icons ascii`, and after every refill. An empty list SHALL show no highlighted row.

#### Scenario: The selected row under truecolor
- **WHEN** the user presses `<Space>ff` in a project with three files on a 24-bit terminal
- **THEN** the first row reads `▎ docs/guide.md`, its `▎` cell is in `PmenuMarkSel` in the theme's sapphire on the selection color and bold, its label cells in `PmenuLabelSel`, bold on the selection color, the float's padding on that row in `PmenuSel`, and the second row in `Pmenu` with no `>` on any row

#### Scenario: The selected row at 16 colors
- **WHEN** the same finder is drawn at 16 colors
- **THEN** the `▎` and label cells carry their groups, whose 16-color attributes are reverse and bold

#### Scenario: The selected row under NO_COLOR
- **WHEN** `NO_COLOR` is set and the user presses `<Space>ff`
- **THEN** the first row reads `▎ docs/guide.md`, its `▎` cell in `PmenuMarkSel` and its label in `PmenuLabelSel`, bold

#### Scenario: The selected row under option.icons ascii
- **WHEN** `option.icons ascii` is set and the user presses `<Space>fr` after opening `lib/beta.rb`
- **THEN** the edge is drawn in `+`, `-`, and `|`, the first row reads `▎ lib/beta.rb` with its `▎` in `PmenuMarkSel` and its label in `PmenuLabelSel`

#### Scenario: The style follows the highlight
- **WHEN** the user presses `<Space>ff` and then `<C-n>`
- **THEN** the second row is the one in `PmenuMarkSel` and `PmenuLabelSel` and the first is in `Pmenu`, reading `  docs/guide.md`

#### Scenario: A grep row is styled as a file row
- **WHEN** the user presses `<Space>fg` and types a word one line holds
- **THEN** the highlighted grep row starts with `▎ ` and is drawn in `PmenuMarkSel` and `PmenuLabelSel`

#### Scenario: No match shows no highlighted row
- **WHEN** the typed text matches no file
- **THEN** the float reads `No matches  Esc close` in `PmenuExtra`

### Requirement: Every picker shows its query in its list float
The file, grep, buffer, and recent files pickers SHALL each show the typed text on the first row of their list float, the prompt `> ` then the text, with the cursor after the text before the command line's cursor in that row and the command-line row blank, the list on the rows after it, the highlight on its row of the list. Enter with no match SHALL open the prompt again on the same text with the cursor in the float. Closing the picker SHALL leave no float and no attachment.

#### Scenario: The query is the list float's first row (the finder)
- **WHEN** `<Space>ff` and "be" are typed, then Left and "x"
- **THEN** the float's first row reads `> be`, then `> bxe`, the cursor is in that row after the text before the command line's cursor, the message row is blank, and the title reads `Files 1/3`

#### Scenario: The query row is above the highlight
- **WHEN** `<Space>ff` and `<C-n>` are typed
- **THEN** the second file is the highlighted row, the third of the float, the query row being the first

#### Scenario: Enter with no match keeps the query in the float
- **WHEN** "zzz" and Enter are typed at the finder's prompt
- **THEN** the mode is command-line, the float's first row reads `> zzz`, and the cursor is in it after the text

#### Scenario: The prompt leaves the float when the finder closes
- **WHEN** the finder is open and Esc is typed
- **THEN** no float remains, the mode is normal, and the prompt is no longer attached to a float

### Requirement: The file finder shows a listed path safely
The rows of the file finder, and the title of its preview, SHALL show each listed path with a control character, a bidirectional mark, a zero-width character, and a line or paragraph separator as a space and a byte of invalid UTF-8 as a question mark, the sanitizer the grep rows use.

#### Scenario: A listed path is shown safely
- **WHEN** the file finder lists a path holding U+202E
- **THEN** its row and the preview title show a space in its place

### Requirement: The grep reads are bounded by their bytes
The grep picker SHALL stop reading the listed files once the files read hold 16 MiB, whatever lines they store, and the title SHALL mark the store as cut.

#### Scenario: The files read are bounded by their bytes
- **WHEN** the listed files hold more than 16 MiB and the last holds the query
- **THEN** the last file is never read, the query matches nothing, and the title marks the stored lines with a plus

### Requirement: The recent files picker names each file by the working directory
The recent files picker SHALL show each path relative to the working directory when it lies below it and absolute otherwise, so a pick opens the file the row names whatever the working directory is.

#### Scenario: The recent files keep naming their files after the working directory changes
- **WHEN** an editor in `/p` opened `lib/alpha.rb` and `lib/beta.rb` and ended, a new editor in `/q` opens `x.rb`, the user presses `<Space>fr`, moves the highlight to the second row, and presses Enter
- **THEN** the float lists `x.rb`, `/p/lib/beta.rb`, and `/p/lib/alpha.rb`, and Enter opens the file `/p/lib/beta.rb`, not a file of that name under `/q`

#### Scenario: A path inside the working directory is shown relative
- **WHEN** an editor in `/p` opened `lib/alpha.rb` and ended, and a new editor in `/p/lib` opens `beta.rb` and the user presses `<Space>fr`
- **THEN** the float lists `beta.rb` and `alpha.rb`

### Requirement: The grep picker's files are read as a task
The grep picker SHALL draw its first frame before its files are read, read them as a task of the async port, and grow its rows as files arrive, with a mark on the count while the load runs. A key typed during the load SHALL filter what has arrived, and closing the picker SHALL cancel the load.

#### Scenario: The first frame comes before the files
- **WHEN** the picker opens over a project of many files
- **THEN** its first frame is drawn before any file is read

#### Scenario: A key during the load
- **WHEN** the user types while files are still being read
- **THEN** the rows filter what has arrived and grow as more arrives

#### Scenario: Closing cancels the load
- **WHEN** the picker is closed during the load
- **THEN** no further file is read

### Requirement: The rows are capped and the title counts lines
At most 200 rows SHALL be kept, and the title SHALL count the matching lines over the lines stored, so a count of lines above 200 shows the cap.

#### Scenario: The rows are capped and the title counts lines
- **WHEN** 250 lines of one file match
- **THEN** 200 rows are kept and the title reads `Grep 250/250`

#### Scenario: The title counts the matching lines over the lines read
- **WHEN** 250 lines of one file and one line of another match
- **THEN** the title reads `Grep 251/251`

### Requirement: The finder is one frame with its keys in the border
The list and the preview of a picker SHALL read as one frame: the preview's box starts in the list's last column, so the two boxes share one edge that the painter joins with `┬` on the top edge and `┴` on the bottom edge (`+` under `option.icons ascii`, no tee under `option.winborder none`, where the boxes keep the column between them), the query on the list's first row, the title on the left with the count. The list's bottom border SHALL hold `⏎ open  ^s split  ^v vsplit  ^t tab` in every picker, dim, from the cell after its corner, and keep it with no preview and across refills.

#### Scenario: The finder is one frame with its keys in the border
- **WHEN** the user presses `<Space>ff` on a 120-column screen in a project with three files
- **THEN** row 2 reads `╭ Files 3/3 ` and dashes up to `┬ docs/guide.md ` and dashes to `╮`, and row 20 reads `╰ ⏎ open  ^s split  ^v vsplit  ^t tab ` and dashes up to `┴` and dashes to `╯`, the keys dim on the float

#### Scenario: The finder's joined frame has one │ between the list and the preview
- **WHEN** the same finder is open
- **THEN** every row between the corners holds one `│` in the column the boxes share

#### Scenario: A finder without a preview keeps its keys
- **WHEN** the screen is 80 columns wide
- **THEN** the list's bottom border holds the keys and its own corners

#### Scenario: The buffer and grep pickers have the finder's keys
- **WHEN** the user opens the buffer picker or the grep picker
- **THEN** the list's bottom border holds the same keys

#### Scenario: The finder's frame under option.icons ascii
- **WHEN** `option.icons ascii` is set and the finder opens on a 120-column screen
- **THEN** the corners and the joints are `+`, the edges `-` and `|`, and the keys stay in the bottom border

### Requirement: The finder styles its rows only with groups the host resolved
The finder SHALL check the host's answer for the group names `PmenuMarkSel` and `PmenuLabelSel` when it activates, and when either was refused it SHALL style the highlighted row with no span, the selection fill alone, so no request names an unresolved group.

#### Scenario: A host that accepts the group names gets the row's spans
- **WHEN** the finder opens and the highlight moves on a host that resolves both names
- **THEN** each restyle holds the highlighted row's `PmenuMarkSel` span on its bar and `PmenuLabelSel` span on its label

#### Scenario: A host that refuses the group names leaves the selection fill alone
- **WHEN** the finder opens and the highlight moves on a host that refuses both names
- **THEN** each restyle holds no span, every request succeeds, and none names group 0

### Requirement: The grep preview marks its matched line with the sapphire bar alone
The grep preview's matched line, which starts with `▎ `, SHALL have its bar drawn in `PmenuMatch`, sapphire and bold on the float, and its text and every other line in `NormalFloat`, with no fill, after every refill and under every color depth; under `NO_COLOR` the bar SHALL be the plain glyph.

#### Scenario: The preview's matched line has the sapphire bar alone
- **WHEN** the user opens the grep picker on a 120-column screen and types a word one line of the highlighted file holds
- **THEN** the bar cell of the preview's matched line is in `PmenuMatch`, bold, sapphire under truecolor and bold and not reversed at 16 colors, with the padding, the space after the bar, the text, and every other line's cells in `NormalFloat`

#### Scenario: The bar follows the highlight
- **WHEN** the highlight moves to a row of another file
- **THEN** the preview of that file has the bar on its matched line

#### Scenario: The matched line's bar under NO_COLOR
- **WHEN** `NO_COLOR` is set
- **THEN** the bar is the plain glyph in `NormalFloat`

### Requirement: The finder's folders are dim and its matched letters sapphire
Each row of the list SHALL draw the folder of its path (the characters up to and including the last `/`) in `PmenuExtra`, the dim group, the file name in the row's own group, and the letters the typed text matched in `PmenuMatch`, sapphire and bold (`PmenuMatchSel` on the highlighted row, whose folder keeps `PmenuLabelSel`), for a file row and for a grep row alike (a grep row's matched words in its text). The finder SHALL do so only where the host resolved the group names and the row's text is printable ASCII, and under `NO_COLOR` the spans SHALL not be drawn.

#### Scenario: A file row has its folder dim and its matched letters sapphire
- **WHEN** the user types `a` in the file picker
- **THEN** the row `lib/alpha.rb` has `lib/` in `PmenuExtra`, the `a` of `alpha.rb` in `PmenuMatch`, and the rest in `Pmenu`

#### Scenario: The highlighted row keeps its label and shows its matched letters
- **WHEN** the highlighted row is `lib/a.txt`
- **THEN** its folder is in `PmenuLabelSel` and the `a` of `a.txt` in `PmenuMatchSel`

#### Scenario: The matched letters are drawn at every color depth
- **WHEN** the theme is `carat-dark` under truecolor or 16 colors
- **THEN** the matched letter is sapphire and bold under truecolor, and the letter and the folder differ from the file name at 16 colors

#### Scenario: Initials and several terms mark every term's place
- **WHEN** the user types `lb rb`
- **THEN** the `l` and the `b` of `lib/beta.rb` are matched for `lb` and the `rb` at its end

#### Scenario: A grep row has its folder dim and its matched words sapphire
- **WHEN** the user types `needle` in the grep picker
- **THEN** the folder of each row is in `PmenuExtra` and each `needle` of its text in `PmenuMatch`, in `PmenuMatchSel` on the highlighted row

#### Scenario: The spans are not drawn under NO_COLOR
- **WHEN** `NO_COLOR` is set
- **THEN** the folder and the matched letters keep the row's group

### Requirement: The finder's empty list names the key that leaves
When no file or line matches the typed text, the list SHALL read the one sentence `No matches  Esc close`, drawn in `PmenuExtra`, the dim group, where the host resolved it, with no row highlighted; the grep picker's hint before any text is typed stays as it is, and under `NO_COLOR` the sentence is plain.

#### Scenario: The finder's empty list names the key that leaves
- **WHEN** the user types `zzz` in the file picker or the grep picker
- **THEN** the list reads `No matches  Esc close` with every cell in `PmenuExtra`

#### Scenario: The empty list under NO_COLOR
- **WHEN** `NO_COLOR` is set and the typed text matches nothing
- **THEN** the sentence is the same and its cells keep the float's group

### Requirement: A file preview stands on the list's text column
A file preview, after the joint at column j, SHALL start its text at j+4 with the pad j+1, the bar column j+2, and the space j+3 empty, the column the grep preview's text has. No coloured cell SHALL touch a border.

#### Scenario: The preview text stands at the grep preview's column
- **WHEN** the finder and the grep picker open on a 120-column and a 160-column screen over a file holding `needle one`
- **THEN** the finder's preview text starts at j+4 with the pad, the bar column, and the space empty, at column 63 at 120, the column the grep preview's text starts at

### Requirement: The empty sentence stands on the list's text column
The finder's and the grep picker's empty sentence `No matches  Esc close`, and the grep picker's hint, SHALL start at b+4 after the left border at b, the pad at b+1 and the mark column and a space between, the column a row's text has: its row's text is two spaces, then the sentence.

#### Scenario: The empty sentence stands on the list's column
- **WHEN** the finder or the grep picker opens at 80, 120, or 160 columns and the typed text matches nothing
- **THEN** `No matches  Esc close` starts at column 5, the column of the list text and of the typed text, the padding and the mark column empty

#### Scenario: The grep hint stands on the list's column
- **WHEN** the grep picker opens with no text typed
- **THEN** its hint starts at column 5

### Requirement: The finder and the grep picker stand on row 2, as wide as the screen
The finder and the grep picker SHALL draw their top border on row 2 and their bottom border on row rows - 4, so a dimmed code row stays free above and below; their box, the list and the preview together, SHALL be cols - 2 cells wide, with its left border on column 1, at every size. The buffer and recent pickers SHALL stand as the finder does.

#### Scenario: The finder stands on row 2 at every size
- **WHEN** the finder or the grep picker opens at 80 by 24, 120 by 36, 160 by 48, and 200 by 50
- **THEN** its box and its depth step together span rows 2 to 20, 2 to 32, 2 to 44, and 2 to 46, and columns 1 to 78, 1 to 118, 1 to 158, and 1 to 198

#### Scenario: The float spans the screen at 120, 160, and 200
- **WHEN** the finder opens on a project whose widest path is 92 cells at 120 by 36, 160 by 48, and 200 by 50 at 24 bits
- **THEN** the frame spans columns 1 to 117, 1 to 157, and 1 to 197, the depth step on columns 118, 158, and 198 and on rows 32, 44, and 46, the top border on row 2 and the bottom border on rows 31, 43, and 45, with 27, 39, and 41 list rows

### Requirement: The finder and the grep picker stand on a depth step
The finder and the grep picker, the buffer and recent pickers included, SHALL draw a depth step under their frame, the list and the preview together, where the host draws it, at 24 bits and at 256 colors with colors on: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group; the boxes are one column narrower and one row shorter, so the frame and its step keep one free cell on each side. Where the step is not drawn, under `NO_COLOR` and at 16 colors, the boxes SHALL take its cells back, reading the cell count from the frame the host answers (`FloatFrame#step`): one column wider and one row taller, so the frame keeps one free cell on each side there too, the joint staying where it is at every depth. The step SHALL NOT animate.

#### Scenario: The step lies under the finder
- **WHEN** the finder opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the boxes span rows 2 to 31 and columns 1 to 117, and the SHADOW cells are column 118 on rows 3 to 32 and row 32 on columns 2 to 118

#### Scenario: No step without colors
- **WHEN** the finder opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

#### Scenario: The frame takes the step's cells back
- **WHEN** the finder or the grep picker opens under `NO_COLOR` or at 16 colors at 80 by 24, 120 by 36, and 160 by 48
- **THEN** the boxes span rows 2 to 20, 2 to 32, and 2 to 44, and columns 1 to 78, 1 to 118, and 1 to 158, the list's path text is 72 cells wide at 80, the joint stays on 40 at 120 and at 160 with the preview's code 73 and 113 cells wide, and one more list and preview row is shown than at 256 colors

#### Scenario: The wide frame takes the step's cells back
- **WHEN** the finder opens at 160 by 48 on a project whose widest path is 92 cells at 16 colors and under `NO_COLOR`
- **THEN** the right border is on column 158, the preview is one cell wider, and the joint stays on 72

### Requirement: A picker with no match keeps its frame
While no row shows, a finder or grep picker on a screen of at least 100 columns SHALL keep its list box, its preview box, and the join between them, the preview pane empty and untitled, so the frame does not change size while the typed text changes. A narrower screen keeps the list alone.

#### Scenario: The finder keeps its frame with no match
- **WHEN** the finder opens at 120 by 36 and the typed text matches no file
- **THEN** the box spans columns 1 to 118, the top border holds `┬` and the bottom border `┴` at column 40, and the preview pane holds no text

#### Scenario: The grep picker keeps its frame while idle
- **WHEN** the grep picker opens at 120 by 36 with no text typed
- **THEN** the box spans columns 1 to 118 with its join and an empty preview pane

### Requirement: Grep rows are columns of path, line number, and code

A grep row SHALL show, after the list's mark, the file's path, 2 cells, the line number, 2 cells, and the line's code, with no colon. The path column SHALL be as wide as the widest path of the whole result set, at most a third of the list's text width, so it does not move while the list scrolls, and narrower when the code would get fewer than 16 cells, the path column giving way first and keeping at least its `…` and one cell; a shorter path SHALL be padded and a longer one cut from the left, to a dim `…` and the last characters of the path. The line numbers SHALL be right-aligned to the widest number of the result set. The code SHALL have its leading blanks stripped, so it starts at one column on every row. A line the list's edge cuts SHALL end in a dim `…` on the last text cell, after its last kept character, and a line that fits SHALL show whole.

#### Scenario: Paths, numbers, and code stand in columns

- **WHEN** the user presses `<Space>fg` at 80, 120, and 160 columns and types a word held by lines of paths of different lengths, at line numbers of one and two digits, one indented
- **THEN** every row shows its path padded to the widest, two cells, its number right-aligned, two cells, and its code from one column, with no colon

#### Scenario: The path column is cut from the left

- **WHEN** a path is longer than a third of the list's text
- **THEN** its row shows a dim `…` and the last characters of the path in the path column, whose width is that third

#### Scenario: A line cut at the list's edge ends in a dim ellipsis

- **WHEN** a matching line is longer than the room of the code
- **THEN** its row ends in a dim `…` on the list's last text cell, and a line that fits shows whole with no `…`

#### Scenario: The path column gives way before the code gets fewer than 16 cells

- **WHEN** the user presses `<Space>fg` at 120 columns and types a word held by a line whose number has three, four, or five digits
- **THEN** the path is cut to 11, 10, or 9 cells, the number is right-aligned in 3, 4, or 5 cells, and the code takes 16 cells ending on column 38, its cut mark on that column

### Requirement: A cut grep line ends in one shape

A grep line the list's edge cuts SHALL end in the dim cut mark right after its last kept character, the blanks that cut left at its end trimmed first, so the mark stands on the cell after the text it keeps; a dim cell SHALL be the mark's, wherever it stands.

#### Scenario: A grep line cut at a blank keeps no blank before the mark

- **WHEN** a matching line is cut where its last kept character is a blank
- **THEN** its row shows the kept text, the dim mark right after it, and no blank between them

### Requirement: A finder path wider than the list is cut from the left
A row of the file, buffer, and recent pickers whose path, counted in cells, a wide character taking two, is wider than the list's path cells (P) SHALL show a dim `…` on its first path cell and then the longest tail of the path that starts at a `/` and fits in the P - 1 cells after it, or, when no such tail fits, the last P - 1 cells of the path; a path that fits SHALL show whole with no mark. The folder part SHALL stay dim and the name bright, the matched letters SHALL shift with the cut, and a match in the hidden part SHALL show no span. The highlighted row SHALL take the same cut. A resize SHALL rebuild the cut rows for the new width and typing SHALL NOT.

#### Scenario: A path that fits shows whole
- **WHEN** the finder opens at 120 by 36 and a listed path is 31 cells wide
- **THEN** the path shows whole on columns 5 to 35 with no `…`

#### Scenario: A path is cut from the left at a slash when the tail fits
- **WHEN** a 54-cell path `carat/plugins/deeply_nested_fixtures/finder/matcher.rb` is listed at 120 by 36 and the query is `matcher`
- **THEN** the row reads `…/finder/matcher.rb` on columns 5 to 23, the `…` and `/finder/` dim and `matcher.rb` bright, the match on columns 14 to 20

#### Scenario: A path with no slash tail that fits is cut at its last cells
- **WHEN** a 52-cell path whose last directory is wider than 33 cells with its name is listed at 120 by 36
- **THEN** the row reads `…` and the last 33 cells of the path on columns 5 to 38

#### Scenario: A wider list keeps a longer tail
- **WHEN** the same 54-cell path is listed at 160 by 48, where the list is as wide as the widest path, 54 cells
- **THEN** the row reads the longest tail, the whole path, on columns 5 to 58, `matcher` marked on columns 49 to 55

#### Scenario: A path of wide characters is cut by its cells
- **WHEN** a path of 20 wide characters and `.md`, 23 characters and 43 cells, is listed at 120 by 36, and another of 15 wide characters, `/`, and `ab.md`, 21 characters and 36 cells
- **THEN** the first reads `…` and its last 15 wide characters and `.md` on columns 5 to 38, and the second reads `…/ab.md` on columns 5 to 11, neither cut on the right by the painter

#### Scenario: A match in the hidden part shows no span
- **WHEN** the query is `deeply matcher` at 120 by 36
- **THEN** no cell of the hidden part or of the `…` is marked and `matcher` is marked on columns 14 to 20

#### Scenario: The highlighted row and the other pickers take the cut
- **WHEN** the cut path is the highlighted row, or the buffer picker lists it
- **THEN** the row reads as the cut row above

#### Scenario: A resize rebuilds the cut
- **WHEN** the screen grows from 120 to 160 columns with the finder open
- **THEN** the row reads the whole path

#### Scenario: A list without a preview shows every path whole
- **WHEN** the finder opens at 80 by 24 on the same project
- **THEN** every path shows whole from column 5

#### Scenario: A path is cut with the new width of the list
- **WHEN** the widest path of the project, 92 cells, is listed at 120 by 36, 160 by 48, and 200 by 50
- **THEN** the row reads a dim `…` and the path's last 33 cells on columns 5 to 38 at 120, a dim `…` and its last 65 cells on columns 5 to 70 at 160, and the whole path on columns 5 to 96 at 200

### Requirement: The finder and grep list are as wide as the widest path
Beside a preview (a screen of at least 100 columns) the list of every picker SHALL have a text width of clamp(P + 2, 36, min(I - 82, floor(I / 2))) cells, P being its listing's widest path in display cells and I being cols - 10, the floor of 36 winning where the minimum is under it. The joint SHALL stand on the list's left border plus its text width plus 3, and the preview SHALL take the rest, at least 80 text cells where the screen has them.

#### Scenario: The list takes its floor at 120
- **WHEN** the finder opens at 120 by 36 on a project of short paths
- **THEN** the list's text is 36 cells wide from column 3, its path text starts on column 5, the joint is on column 40, the preview's code runs 72 cells from column 44, and the right border stands on column 117

#### Scenario: A short project keeps the floor at 160
- **WHEN** the finder opens at 160 by 48 on a project of short paths
- **THEN** the list starts on column 1 with a text of 36 cells, the joint is on column 40, and the preview's code runs 112 cells from column 44

#### Scenario: The list is as wide as the widest path
- **WHEN** the finder opens on a project whose widest path is 92 cells at 120 by 36, 160 by 48, and 200 by 50, and on one whose widest path is 50 cells at 160 by 48 and 200 by 50
- **THEN** the joint is on column 40, 72, and 98 for the first, with the preview's text from column 44 to 115, 76 to 155, and 102 to 195, and on column 56 at both sizes for the second, with the preview's text from column 60 to 155 and from 60 to 195

#### Scenario: The list keeps its floor of 36
- **WHEN** the finder opens on a project whose widest path is 20 cells at 120 by 36, 160 by 48, and 200 by 50
- **THEN** the joint is on column 40 at every size and the preview's text runs from column 44 to column cols - 5

#### Scenario: The list never gets fewer than 34 path cells
- **WHEN** the finder opens at 100 by 36
- **THEN** the list's text is 36 cells wide, the joint is on column 40, and the preview's code runs 52 cells

### Requirement: The finder and grep joint never moves while typing
P SHALL be measured once, when the picker opens: the project's files for the finder and the grep picker, so their joints match, the listed buffers for the buffer picker, the recent files for the recent picker. The widths SHALL follow that listing and the screen's size alone, so no key and no match count moves the joint and a resize does. Without a preview the list SHALL keep the width it has.

#### Scenario: Grep and the other pickers share the joint
- **WHEN** the grep picker or the buffer picker opens at 120 or 160 columns over a project of short paths
- **THEN** its list and preview have the finder's columns

#### Scenario: Grep and the other pickers share the wide joint
- **WHEN** the grep picker opens at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells, and the buffer picker over the same project with one short buffer open
- **THEN** the grep picker's boxes are the finder's, and the buffer picker's list is 36 cells wide with the joint on column 40

#### Scenario: A narrow screen has no preview
- **WHEN** the screen is 99 columns wide or 80 by 24 and the finder opens
- **THEN** only the list shows, with the width it had before

#### Scenario: A narrow screen keeps its list
- **WHEN** the finder opens at 100 by 30 and at 80 by 24
- **THEN** the joint is on column 40 with the preview's text from 44 to 95 at 100, and at 80 the list alone spans columns 1 to 77 on rows 2 to 19, 15 list rows

#### Scenario: Typing never moves the joint and a resize widens the preview
- **WHEN** the user types text that matches one file, many, or none, or grep's count grows, and then the screen grows from 120 to 160 columns on a project of short paths
- **THEN** the boxes stay as they were while typing, and the joint stays on column 40 on the resize while the preview widens

#### Scenario: Typing never moves the wide joint and a resize does
- **WHEN** the user types a query that leaves only short paths, one match, or none at 160 by 48 on a project whose widest path is 92 cells, and then the screen grows to 200 by 50
- **THEN** the boxes stay as they were while typing and the joint moves from column 72 to column 98 on the resize

### Requirement: A float row that runs past the last text cell ends in a dim ellipsis
A row of a float that is not a menu and does not wrap, whose text, past the window's left, is wider than the float's text area, SHALL keep its characters on every text cell but the last, trim the spaces it kept at its end (never back past the first text cell), and put one `…` (U+2026) right after the last kept character, so the mark stands on the last text cell at the latest; a wide character that would take the last two cells SHALL be dropped and the mark follow the last character kept; a line exactly as wide as the text area SHALL end on its last cell with no mark; the cell after the text area SHALL stay padding. The mark SHALL be in the dim group on the float layer, painted after the row's tokens, the plain glyph under `NO_COLOR`, and under `option.icons ascii` the three cells `...` ending on the last text cell at the latest. The finder's and the grep's preview floats wrap their lines instead and SHALL show no such mark; a window, the editor or a diff window, SHALL keep the clean cut with no mark.

#### Scenario: A float row past the last text cell ends in a dim ellipsis
- **WHEN** a float that does not wrap shows a line one cell wider than its text area
- **THEN** the line's characters end on the cell before the last text cell, the last text cell holds `…` in the dim group on the float layer, and the cell after it is blank

#### Scenario: A line exactly as wide as the float has no mark
- **WHEN** a float that does not wrap shows a line as wide as its text area
- **THEN** the line ends on the last text cell and no `…` is on the row

#### Scenario: The mark under NO_COLOR and under ascii
- **WHEN** a float row is cut under `NO_COLOR` and under `option.icons ascii`
- **THEN** the mark is the plain `…` in the first and `...` ending on the last text cell at the latest in the second

#### Scenario: A preview row has no ellipsis
- **WHEN** the finder or the grep picker previews a line wider than its text area
- **THEN** the line wraps on further rows and no preview row holds `…`

#### Scenario: A window keeps the clean cut
- **WHEN** a file's line wider than the editor window is shown with wrapping off
- **THEN** it runs to the window's last text column and no `…` is on its row

### Requirement: A preview line that runs past the last text cell wraps
The finder's and the grep picker's preview floats SHALL open with wrap, so a preview line wider than the text room (the float's text cells less the two of its mark column, which hold the bar or two spaces) goes on further rows: each further row starts with a faint `↪` and a space in the mark column (the joint plus 2 and plus 3) and its text on the text column (the joint plus 4) after the hang, min(the line's indent once the shared indent is hidden, 24, floor(room / 2)); a row breaks after the last space or one of `,`, `(`, and `.` within its last 16 cells, else at the last text cell, and a wide character is never split. The mark column is empty on a file preview's rows and a grep preview's unmarked rows, so the wrap costs no text cell, and a grep preview's bar `▎` stays on its line's first row. Rows fill top down and a line whose rows pass the bottom shows the rows that fit; nothing is cut sideways and no preview row ends in `…`. The mark is `>` under `option.icons ascii` and the plain `↪` under `NO_COLOR`.

#### Scenario: A long preview line wraps at 120, 160, and 200
- **WHEN** the finder previews a file whose second line is four spaces and 100 `a`, at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells
- **THEN** the line takes two rows at each size, the first holding four spaces and 68, 76, and 90 `a` from the joint plus 4 and the second the mark on the joint plus 2, the hang of 4, and the rest, and a line of 91 cells takes two rows at 120 and 160 and one at 200

#### Scenario: A line breaks after a space within its last 16 cells
- **WHEN** a preview line of 60 `x`, a space, and 30 `y` meets a text room of 72 cells, and of 80 cells
- **THEN** it breaks after the space at 72, the 30 `y` on the next row, and at the last text cell at 80, the first row holding 19 `y` and the next 11

#### Scenario: A continuation hangs by the line's indent, at most 24
- **WHEN** a preview line is indented 40 cells and holds 80 `b` at 120 by 36
- **THEN** its second row holds the mark on the joint plus 2, 24 blank cells of hang, and the rest from the joint plus 28

#### Scenario: The mark is faint, plain under NO_COLOR, and > under ascii
- **WHEN** a preview line wraps in the dark and light themes, under `NO_COLOR`, and under `option.icons ascii`
- **THEN** the mark is the faint tone on the float layer, the plain `↪` in the float's own group, and `>`

#### Scenario: The grep preview keeps its bar on the first row
- **WHEN** the grep picker previews a hit line of 120 cells at 120 by 36
- **THEN** the bar stands on the joint plus 2 on the line's first row, its rest on a row that starts with the mark, and no row of it ends in `…`

### Requirement: Ctrl-D and Ctrl-U move the highlight half a page
In the finder's prompt, in the file, grep, buffer, and recent pickers, `<C-d>` SHALL move the highlight down and `<C-u>` up by floor(list rows / 2) matches, at least one, stopping at the first and the last match and changing nothing at either end. The list SHALL keep its own top, which moves by the same amount, clamped to 0 and to matches less the list rows, so the highlight keeps its screen row as Vim's `<C-d>` does; `<C-n>`, `<C-p>`, `<Down>`, and `<Up>` SHALL scroll the list only when the highlight leaves its rows, and a change of the query SHALL put the top back to 0. Each key that moves the highlight SHALL refresh the preview once, reading the newly highlighted file once and none of the files it skipped, a grep preview recentring on its hit's line; a key that changes nothing SHALL read nothing.

#### Scenario: A page is half the list rows
- **WHEN** the finder lists 100 files and the user presses `<C-d>` at 80 by 24, 120 by 36, 160 by 48, and 200 by 50
- **THEN** the highlight moves 7, 13, 19, and 20 matches and stays on the list's first row, and `<C-u>` moves it back

#### Scenario: The highlight keeps its screen row and stops at the ends
- **WHEN** the finder lists 100 files at 120 by 36 and the user presses `<C-d>` nine times and `<C-u>` nine times
- **THEN** the highlight stands on matches 13, 26, 39, 52, 65 (row 4), 78 (row 9), 91 (row 22), 99 (row 30), and 99 again with no read, then on 86, 73, 60, 47, 34 (row 30), 21 (row 25), 8 (row 12), 0 (row 4), and 0 again with no read

#### Scenario: The arrows scroll only when the highlight leaves the rows
- **WHEN** the highlight is on match 34 on row 30 with the list's top at 8 and the user presses `<Up>`
- **THEN** the highlight moves to match 33 on row 29 and the top stays at 8

#### Scenario: The preview reads the highlighted file once for each key
- **WHEN** the user presses `<C-d>` on 100 files
- **THEN** the one file read is the file the highlight lands on, none of the 12 it skipped

#### Scenario: Grep pages its hits and the preview recentres
- **WHEN** the grep picker lists 60 hits at 120 by 36 and the user presses `<C-d>`
- **THEN** the highlight moves 13 hits and stays on row 4, the preview's bar standing on the new hit's line

#### Scenario: The buffer and recent pickers page
- **WHEN** the buffer picker or the recent picker lists 40 files at 120 by 36 and the user presses `<C-d>` three times
- **THEN** the highlight moves 13 matches, then 13 more, then stops on the last match on row 30

### Requirement: The paging keys are the finder's prompt's alone and show in the border
`<C-d>` and `<C-u>` SHALL be bound to the finder's actions `plugin.finder.page_down` and `plugin.finder.page_up` only while a picker's prompt is open, as two entries of the keys the picker's prompt takes, so `:` and the palette keep `<C-u>` as `cmdline.delete_line` before the finder opens and after it closes; in the finder `<C-w>` deletes the query a word at a time and `<BS>` a character. The picker SHALL show `^d ^u page` in a border, dim as the list's keys: with a preview in the preview's bottom border from the joint plus 2, the list's keys staying on columns 3 to 37 and the tee on the joint; with no preview after the list's keys, 2 cells apart, from 64 columns, where the whole line (47 cells from column 3) fits; on a narrower screen the page keys SHALL drop first and the list's keys stay as they are. A resize SHALL move the keys between the two borders, and every picker (files, grep, buffers, recent) SHALL show them.

#### Scenario: The command line keeps Ctrl-U as delete line
- **WHEN** the user types `:abc<C-u>` with the finder never opened, and again after it opened and closed
- **THEN** the command line is empty each time

#### Scenario: The page keys sit in the preview's bottom border
- **WHEN** the finder opens at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells
- **THEN** the bottom border reads the list's keys on columns 3 to 37, `┴` on the joint 40, 72, and 98, and `^d ^u page` from the joint plus 2, dim

#### Scenario: The page keys follow the list's keys with no preview
- **WHEN** the finder opens at 80 by 24, and at 64 by 24
- **THEN** the bottom border reads `⏎ open  ^s split  ^v vsplit  ^t tab  ^d ^u page` on columns 3 to 49

#### Scenario: Narrow screens drop the page keys first
- **WHEN** the finder opens at 63 by 24
- **THEN** the bottom border holds the list's keys alone

#### Scenario: Every picker shows the page keys, and a resize moves them
- **WHEN** the grep, buffer, or recent picker opens at 120 by 36, or the finder resizes from 120 by 36 to 80 by 24 and back
- **THEN** the page keys stand in the preview's border at 120 and in the list's border at 80
