# file-explorer Specification

## Purpose
The file explorer is the built-in file tree plugin: a side window listing the working directory as a tree with icons, from which the user opens, creates, renames, and deletes files with keys that follow common Neovim tree plugin conventions.

## Requirements

### Requirement: The explorer is a built-in plugin enabled by default
The `explorer` plugin SHALL be compiled into the editor and enabled by the shipped configuration with the lines `plugin.explorer.enabled true`, `plugin.explorer.width 0` (the width rule below), `plugin.explorer.side left`, `plugin.explorer.show_hidden false`, and `plugin.explorer.ignore .git build tmp`. Its default binding SHALL be `<leader>e` in normal mode for `plugin.explorer.toggle`, given by the plugin, so a user binding of the same keys replaces it.

#### Scenario: Enabled with its options
- **WHEN** the editor starts with the shipped configuration
- **THEN** the explorer plugin is enabled and its `width` option reads "0"

#### Scenario: Disabled by the configuration
- **WHEN** a configuration line is "plugin.explorer.enabled false" and `<leader>e` is pressed
- **THEN** no tree window opens

### Requirement: Toggling opens, focuses, or closes the tree
`<leader>e` and `:Explorer` SHALL open the tree in a side window of the configured width at the configured side when it is not shown in the current tab page and make it current, SHALL make it current when it is shown but another window is current, and SHALL close it when it is current. `plugin.explorer.focus` SHALL open or focus it and never close it.

#### Scenario: Open
- **WHEN** the editor shows "a.txt" in an 80-column terminal and `<leader>e` is pressed
- **THEN** a 30-column window at the left shows the tree and is current, and the other window shows "a.txt"

#### Scenario: Focus from the file window
- **WHEN** the tree is open, `<C-w>l` moves to the file window, and `<leader>e` is pressed
- **THEN** the tree window is current again and there are still two windows

#### Scenario: Close from the tree
- **WHEN** the tree is current and `<leader>e` is pressed
- **THEN** the tree window closes and one window remains

#### Scenario: Ex command toggles
- **WHEN** ":Explorer" is run twice
- **THEN** the tree opens and then closes

#### Scenario: Right side
- **WHEN** the configuration sets the `side` option to "right" and the tree is opened
- **THEN** the tree window is at the right edge

### Requirement: The tree lists the root and its entries in order
The root, which is the working directory when the tree first opens, SHALL have no line of its own, the tab row's head naming it: the first line SHALL be the first entry of the root. Each entry SHALL be on its own line, indented two spaces per level below the root's entries, as the entry's icon, a space, and its name; directories SHALL come before files, and each group SHALL be sorted by name ignoring case. Every line SHALL start with a one-cell marker column. A root with no entry to list SHALL show the one line ` Empty folder  a add`, dim in the comment group, which names the key that creates, and no entry stands on it.

#### Scenario: Top level
- **WHEN** the working directory "proj" holds "b.rb", "Lib/", "a.md", and "docs/", and the tree is opened with the ascii icon set
- **THEN** the lines are " > docs", " > Lib", " m a.md", and " r b.rb"

#### Scenario: Nested
- **WHEN** "docs" is expanded and holds "guide.md"
- **THEN** the line after " - docs" is "   m guide.md"

#### Scenario: An empty folder names its key
- **WHEN** the tree is opened on a root with no entry to list
- **THEN** its one line is ` Empty folder  a add`, drawn in the comment group, and `a` creates in the root

#### Scenario: The tree starts at the root's entries
- **WHEN** the tree is opened on "proj" holding "docs/" and "a.md" with the unicode icon set
- **THEN** the head above the tree names "proj", the first tree row is " ▸ docs", and no line of the tree is the root

### Requirement: Hidden and ignored entries are filtered
Entries whose name starts with "." SHALL be hidden unless the `show_hidden` option is true or `H` toggled them on, and entries whose name is in the `ignore` option SHALL never be shown. `H` SHALL toggle hidden entries and redraw the tree.

#### Scenario: Hidden by default
- **WHEN** the root holds ".env", ".git/", and "a.rb"
- **THEN** only "a.rb" is listed

#### Scenario: Toggle hidden
- **WHEN** `H` is pressed in the tree
- **THEN** ".env" is listed and ".git" is still not

### Requirement: Icons come from the icon table by name
Each line SHALL use the configured icon set: folder_closed or folder_open for a directory by its state, symlink for a symbolic link, and for a file the icon of its type: ruby for ".rb", json for ".json", markdown for ".md", toml for ".toml", makefile for "Makefile", shell for ".sh", c for ".c" and ".h", yaml for ".yml" and ".yaml", git for ".gitignore", ".gitattributes", and ".gitmodules", lock for ".lock", and default otherwise.

#### Scenario: Unicode set
- **WHEN** the icons option is "unicode" and the root holds "a.rb" and "src/"
- **THEN** the lines are " ▸ src" and " ◊ a.rb"

#### Scenario: Nerd set
- **WHEN** the icons option is "nerd" and the root holds "Makefile"
- **THEN** its line holds the makefile glyph of the nerd set before " Makefile"

#### Scenario: Symlink
- **WHEN** the root holds a symbolic link "link"
- **THEN** its line uses the symlink icon

### Requirement: The current file is marked and revealed
The line of the file shown in the current window SHALL carry the `current` icon, the bar, in the marker column and SHALL be the current row, drawn as the selected row of design section 5 (the host's `mark_scratch_row`): the bar in its marker cell in `PmenuMarkSel` and the rest of the row, the label, bold in `PmenuLabelSel` on the selection fill (the bar and the bold label under `NO_COLOR` too), and the directories between the root and that file SHALL be expanded, when the tree opens and whenever another file becomes current. A file outside the root, an unnamed buffer, or a plugin window SHALL change nothing.

#### Scenario: Revealed on open
- **WHEN** the editor shows "lib/deep/x.rb" and the tree is opened with the ascii set
- **THEN** "lib" and "deep" are expanded, the line of "x.rb" starts with "|", and the tree's cursor is on it

#### Scenario: Follows another file
- **WHEN** the tree is open and ":e docs/guide.md" is run in the file window
- **THEN** "docs" is expanded and the line of "guide.md" is marked

#### Scenario: The current row is a full-width highlight
- **WHEN** the tree is open with the unicode icon set and "a.md" is the current file
- **THEN** the first cell of the "a.md" row holds "▎" in `PmenuMarkSel`, its other cells across the window are in `PmenuLabelSel`, and the other rows are not

#### Scenario: The highlight follows the current file
- **WHEN** ":e b.rb" is run in the file window
- **THEN** the highlight and the bar are on the "b.rb" row and the "a.md" row has neither

#### Scenario: The explorer's current row is the bar and a bold label across the tree
- **WHEN** the tree is open at 24-bit color, at 16 colors, and under `NO_COLOR`
- **THEN** the current row's first cell is in `PmenuMarkSel` and its other cells in `PmenuLabelSel` in each

### Requirement: Enter toggles a directory and l expands one, both open a file
`<CR>` and `l` on a file SHALL show it in the previously used window that shows a file, or the first such window in layout order, make that window current, and show the opened message; when no window of the tab page shows a file, it SHALL be shown in a new window beside the tree, which keeps its width. On a collapsed directory both SHALL expand it; on an expanded one `<CR>` SHALL collapse it and `l` SHALL leave it expanded. `o` SHALL act as `<CR>`.

#### Scenario: Open a file
- **WHEN** the cursor in the tree is on "b.rb" and `<CR>` is pressed
- **THEN** the file window shows "b.rb", is current, and the tree is still open

#### Scenario: Enter toggles a directory
- **WHEN** `<CR>` is pressed twice on "docs"
- **THEN** "docs" is expanded after the first and collapsed after the second, and the cursor is on the line of "docs" after each

#### Scenario: l leaves an expanded directory expanded
- **WHEN** `l` is pressed twice on "docs"
- **THEN** "docs" is expanded after each, and the cursor is on the line of "docs"

#### Scenario: Expand and collapse with o
- **WHEN** `o` is pressed twice on "docs"
- **THEN** "docs" is expanded after the first and collapsed after the second

#### Scenario: Only the tree is left
- **WHEN** the file window was closed with `<C-w>c`, leaving only the tree, and `<CR>` is pressed on "b.rb"
- **THEN** there are two windows, the tree is 30 columns wide, and the other window shows "b.rb"

### Requirement: h collapses or moves to the parent
`h` on an expanded directory SHALL collapse it and keep the cursor on its line; on a file or a collapsed directory it SHALL move the cursor to the line of its parent directory; on a top-level entry, whose directory is the root, it SHALL do nothing.

#### Scenario: Collapse
- **WHEN** "docs" is expanded and `h` is pressed on it
- **THEN** "docs" is collapsed and the cursor is on its line

#### Scenario: Parent
- **WHEN** the cursor is on "guide.md" inside "docs" and `h` is pressed
- **THEN** the cursor is on the line of "docs"

#### Scenario: Parent of a collapsed directory
- **WHEN** "lib" is expanded, the cursor is on the collapsed "deep" inside it, and `h` is pressed
- **THEN** the cursor is on the line of "lib" and "deep" stays collapsed

#### Scenario: Top-level entry
- **WHEN** the cursor is on a top-level entry and `h` is pressed
- **THEN** the cursor and the tree are unchanged

### Requirement: Files open in splits and tab pages
`s` and `v` on a file SHALL open it in a new window split horizontally or vertically from the previously used file window. `t` SHALL open it as the tab the top row shows: under `option.gt buffers` a buffer tab in that file window, the focus in it and the tree kept, under `option.gt tabpages` a new tab page, and with no file window beside the tree a file window as `l` opens. On a directory they SHALL do nothing. A name holding a space or a `|` SHALL open as it is named.

#### Scenario: Horizontal split
- **WHEN** `s` is pressed on "b.rb" with the tree and one file window
- **THEN** there are three windows and the current one shows "b.rb"

#### Scenario: Vertical split
- **WHEN** `v` is pressed on "b.rb"
- **THEN** there are three windows side by side and the current one shows "b.rb"

#### Scenario: t opens a buffer tab
- **WHEN** "a.md" is shown beside the tree and `t` is pressed on "b.rb"
- **THEN** one tab page remains, the top row shows "a.md" and "b.rb", the file window shows "b.rb" and is current, the tree stays open, and `gT` then shows "a.md" in the file window

#### Scenario: t on a listed file shows its tab
- **WHEN** "a.md" and "b.rb" are listed, "b.rb" is shown beside the tree, and `t` is pressed on "a.md"
- **THEN** the file window shows "a.md", the listed buffers are still "a.md" and "b.rb", and one tab page remains

#### Scenario: Tab page
- **WHEN** `option.gt tabpages` is set and `t` is pressed on "b.rb"
- **THEN** there are two tab pages and the current one shows "b.rb"

#### Scenario: t from a lone tree opens a file window
- **WHEN** the file window was closed with `<C-w>c`, leaving only the tree, and `t` is pressed on "alpha.txt"
- **THEN** one tab page remains, holding the tree and a file window that shows "alpha.txt" and is current

#### Scenario: t from a lone tree under tab pages opens a file window
- **WHEN** `option.gt tabpages` is set, the file window was closed with `<C-w>c`, leaving only the tree, and `t` is pressed on "alpha.txt"
- **THEN** one tab page remains, holding the tree and a file window that shows "alpha.txt" and is current

#### Scenario: A name with a space in a split
- **WHEN** `s` is pressed on "my notes.md"
- **THEN** there are three windows and the current one shows "my notes.md" with its text

#### Scenario: A name with a bar in a tab page
- **WHEN** `option.gt tabpages` is set and `t` is pressed on "a|b.md"
- **THEN** there are two tab pages and the current one shows "a|b.md" with its text

### Requirement: a creates a file or a directory
`a` SHALL prompt for a name in the command-line row and create, under the directory of the entry under the cursor (the entry itself when it is a directory, else its directory, the root for a top-level file), an empty file, or a directory when the name ends with "/"; the tree SHALL be redrawn with that directory expanded and the cursor on the new entry. An empty name, Escape, or a refusal from the host SHALL create nothing, a refusal showing its message as an error.

#### Scenario: Create a file
- **WHEN** `a` is pressed on the top-level file "a.md" and "new.rb" Enter is typed
- **THEN** "new.rb" exists on disk and is listed

#### Scenario: Create a directory
- **WHEN** `a` is pressed and "pkg/" Enter is typed
- **THEN** the directory "pkg" exists and is listed among the directories

#### Scenario: Prompt cancelled
- **WHEN** `a` is pressed and Escape is pressed
- **THEN** nothing is created and the mode is normal

#### Scenario: Name taken
- **WHEN** `a` is pressed and "b.rb" Enter is typed while "b.rb" exists
- **THEN** the message row shows "Already exists: b.rb" as an error

### Requirement: r renames an entry
`r` SHALL prompt for a new name with the current name as the initial text and rename the entry in its directory; an open buffer of the renamed file SHALL show the new path. A name with a path separator, an empty name, or an existing name SHALL be refused with a message.

#### Scenario: Rename an open file
- **WHEN** "b.rb" is open in the file window and `r` is pressed on it, the text is cleared, and "c.rb" Enter is typed
- **THEN** "c.rb" exists, "b.rb" does not, and the file window's buffer path is "c.rb"

#### Scenario: Separator refused
- **WHEN** a rename to "x/y.rb" is typed
- **THEN** the message is "Name contains a path separator: x/y.rb" and nothing changed on disk

### Requirement: d deletes after confirmation
`d` SHALL ask "Delete <name>? (y/n): " and delete a file or an empty directory when the answer is "y" or "yes" in any case; any other answer or Escape SHALL show "Delete cancelled" and delete nothing. A non-empty directory SHALL be refused with "Directory not empty: <path>". An open buffer of the deleted file SHALL stay and become modified.

#### Scenario: Confirmed
- **WHEN** `d` is pressed on "a.md" and "y" Enter is typed
- **THEN** "a.md" no longer exists and is not listed

#### Scenario: Declined
- **WHEN** `d` is pressed on "a.md" and "n" Enter is typed
- **THEN** "a.md" still exists and the message is "Delete cancelled"

#### Scenario: Non-empty directory
- **WHEN** `d` is pressed on "docs", which holds a file, and "y" Enter is typed
- **THEN** "docs" still exists and the message is "Directory not empty: docs"

#### Scenario: Open buffer becomes modified
- **WHEN** "a.md" is open in the file window and is deleted from the tree
- **THEN** the buffer is still listed and is modified

### Requirement: The root moves up and down
`-` SHALL make the parent of the root the new root, keeping the old root expanded; `C` SHALL make the directory under the cursor, or the directory of the file under the cursor, the new root.

#### Scenario: Up
- **WHEN** the root is "/home/ada/proj" and `-` is pressed
- **THEN** the first line is "proj", listed expanded, with its entries below it

#### Scenario: Into a directory
- **WHEN** `C` is pressed on "docs"
- **THEN** the first line is the first entry of "docs"

### Requirement: Refresh, close, and help
`R` SHALL list the directories again from disk, `q` SHALL close the tree window, and `?` SHALL show a one-line summary of the tree's keys in the message row. Every other key SHALL fall through to the normal keymap, so `j`, `k`, `gg`, and `G` move the cursor in the tree.

#### Scenario: Refresh
- **WHEN** a file "z.rb" is written to the root outside the tree and `R` is pressed
- **THEN** "z.rb" is listed

#### Scenario: Close
- **WHEN** `q` is pressed in the tree
- **THEN** the tree window is gone

#### Scenario: Help
- **WHEN** `?` is pressed in the tree
- **THEN** the message row starts with "<CR>/o toggle"

#### Scenario: Movement falls through
- **WHEN** `j` is pressed on the first row
- **THEN** the cursor is on the second row of the tree

### Requirement: ExplorerFind reveals the current file
`:ExplorerFind` SHALL open the tree when it is not shown, reveal and mark the current file, make the tree current, and put its cursor on that file's line.

#### Scenario: Find from the file window
- **WHEN** the tree is open but collapsed, the file window shows "lib/deep/x.rb", and ":ExplorerFind" is run
- **THEN** the tree is current with its cursor on the line of "x.rb"

### Requirement: The tree window keeps its width and quits with the editor
The tree window SHALL keep its width on `<C-w>=` and on terminal resizes, `<C-w>h` and `<C-w>l` SHALL move between it and the file window, ":q" in the tree SHALL close only the tree, and ":q" in the last file window SHALL end the editor even while the tree is open.

#### Scenario: Equalize
- **WHEN** the tree is open, the file window is split vertically, and `<C-w>=` is pressed
- **THEN** the tree is still 30 columns wide

#### Scenario: Quit with the tree open
- **WHEN** the tree is open, `<C-w>l` moves to the file window, and ":q" is run on an unmodified buffer
- **THEN** the editor ends

### Requirement: A name that is not UTF-8 is listed
An entry whose name is not valid UTF-8 SHALL be listed in its place with each byte outside a well-formed sequence drawn as one U+FFFD cell, and the explorer SHALL stay enabled.

#### Scenario: Hostile names in the tree
- **WHEN** the working directory holds "caf\xE9.md" and "\xF4\x90\x80\x80.md" and the tree is opened with the ascii icon set
- **THEN** the tree lists both names, the screen shows them as "caf\u{FFFD}.md" and "\u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD}.md", and the explorer plugin is still enabled

### Requirement: Icons are drawn in their file type's color
Each line's icon SHALL be drawn in the file-icon group of its kind: `DevIconFolder` for a directory, `DevIconSymlink` for a symbolic link, the group of its file type for a file (`DevIconRb`, `DevIconJson`, `DevIconMd`, `DevIconToml`, `DevIconMakefile`, `DevIconSh`, `DevIconC`, `DevIconYml`, `DevIconGitIgnore`, `DevIconLock`), and `DevIconDefault` otherwise; the rest of the line SHALL keep the normal group. In every shipped palette every file icon group SHALL be written in the dim role and `DevIconFolder` in the faint role, so the glyph carries the type and no icon takes a hue.

#### Scenario: A Ruby file and a directory
- **WHEN** the icons option is "unicode", the root holds "b.rb" and "docs/", and the tree is shown
- **THEN** the cell of "▸" on the "docs" line is in DevIconFolder, the cell of "◊" on the "b.rb" line is in DevIconRb, and the cells of "b.rb" are in the normal group

#### Scenario: The icons are quiet
- **WHEN** each shipped palette is drawn
- **THEN** the twelve file-icon groups other than `DevIconFolder` are the dim role with no background and no attribute, and `DevIconFolder` is the faint role, at 24 bits and 256 colors

#### Scenario: Syntax off
- **WHEN** `:syntax off` is run with the tree shown
- **THEN** every icon cell is in the normal group

### Requirement: The icon colors follow the syntax switch
The tree's icons SHALL be drawn plain while syntax highlighting is off.

#### Scenario: Syntax on again
- **WHEN** `:syntax on` follows `:syntax off` with the tree shown
- **THEN** the cell of "◊" on the "b.rb" line is in DevIconRb again

### Requirement: A toggled directory keeps the cursor
After `<CR>`, `l`, `h`, or `o` expands or collapses a directory, the cursor SHALL stay on that directory's line, for a directory nested in another too and when the tree was made current with a window command.

#### Scenario: A nested directory
- **WHEN** "lib" is expanded and `<CR>` is pressed twice on "deep" inside it
- **THEN** "deep" is expanded after the first and collapsed after the second, "lib" stays expanded, and the cursor is on the line of "deep" after each

#### Scenario: The tree reached with Ctrl-W
- **WHEN** the tree is left with `<C-w>l`, entered again with `<C-w>h`, and `<CR>` is pressed twice on "docs"
- **THEN** "docs" is expanded after the first and collapsed after the second, and the cursor is on the line of "docs"

### Requirement: The explorer toggle hides a tree that is the last window
`<leader>e` in the tree window SHALL hide the tree also when it is the editor's last window: a file window showing the first listed file buffer, or a new empty buffer when none is listed, SHALL take its place, focused, instead of the refusal E444.

#### Scenario: The explorer toggle in a lone tree opens a file window
- **WHEN** the tree is open, ":only" is run in it, and `<leader>e` is pressed
- **THEN** one window remains, showing "a.md", and no message is shown

### Requirement: The tree shows each file's git state
Inside a git repository under a root of `language.trusted_roots`, the tree SHALL show the state of a changed file as one letter in the last cell of its row, right-aligned with a space before it: `M` for a modified file (a rename, a copy, and a conflict included), `A` for an added one, `?` for an untracked one, and `D` for a deleted one, drawn in the file-icon groups the themes color cyan (`DevIconSymlink`), green (`DevIconSh`), dim (`DevIconDefault`), and red (`DevIconRb`); and a folder holding a changed file at any depth, collapsed or not, SHALL show the icon set's modified glyph (the dot) in the last cell in the cyan group. A file git does not list, and every row of a tree outside a git repository, SHALL show nothing there. A name too long to leave room for the mark SHALL be cut with an ellipsis. A path git gave that holds a control character or an invisible format character (U+202E, U+200B, the soft hyphen, U+0600 to U+0605, U+06DD, U+070F, U+08E2, U+180E, U+2060 to U+206F, U+FFF9 to U+FFFB, U+1D173 to U+1D17A, a tag character U+E0000 to U+E007F, an escape) SHALL show `!` in dim in place of its letter, and its row SHALL show each such character in the name as `?`; no text of git's is drawn.

#### Scenario: A modified, an added, an untracked, and a deleted file
- **WHEN** git lists ` M b.rb`, `A  c.txt`, `?? d.txt`, and ` D gone.txt` and the tree shows those files
- **THEN** their rows end in `M` in cyan, `A` in green, `?` in dim, and `D` in red, in the last cell

#### Scenario: A folder holding a change
- **WHEN** git lists `?? lib/deep/x.rb` and `lib` is collapsed
- **THEN** the `lib` row ends in the dot in cyan, and a folder holding no change shows none

#### Scenario: A tree outside a git repository
- **WHEN** git does not answer a repository root for the tree's root
- **THEN** no row shows a mark

#### Scenario: A narrow explorer colors no mark that is not drawn
- **WHEN** the explorer's width is under six cells and a file is modified
- **THEN** no mark is drawn and no cell of its row is colored as a mark

#### Scenario: A path holding a format code point shows a marker
- **WHEN** git lists a file whose name holds U+202E
- **THEN** its row shows the name with `?` for U+202E and `!` in dim in the last cell

### Requirement: The git state is read as tasks on the async port
The tree SHALL read the state when it opens, on the refresh key, and when its root changes, as three program tasks of the async port and never through a blocking request: `git rev-parse --show-toplevel` from the tree's root, the check of the repository's filter drivers from the repository root, and `git status --porcelain -z --untracked-files=all` from it, each carrying the safety words (`-c protocol.ext.allow=never -c core.fsmonitor=false`), `-C DIRECTORY`, and `--no-optional-locks`. The tree SHALL be drawn and keys handled while git runs, the marks appearing when the status answers. A repository whose own configuration (its file, a file it includes, or config.worktree) sets a filter driver SHALL show no mark and run no status. A refusal of the host (a root outside `language.trusted_roots`, git not on the PATH), a failed task, and a text that is not a repository root SHALL leave no mark and no message, and the marks read for an earlier root SHALL be dropped, so no row of a new root shows a letter or a dot of the old one. A status of 65,532 bytes or more SHALL be read as cut: its last record is dropped.

#### Scenario: The letters come from tasks
- **WHEN** the tree opens in a trusted repository
- **THEN** the tree is drawn with no mark at once, nothing has run, and git is then asked for the root, the filter drivers, and the status as tasks with the safety words

#### Scenario: A slow git leaves keys handled and frames drawn
- **WHEN** git has not answered the status and a key moves the cursor
- **THEN** the key is handled and a frame drawn, and the marks appear when git answers

#### Scenario: Outside a trusted root no git runs
- **WHEN** the tree's root is outside every root of `language.trusted_roots`
- **THEN** no git runs and no row shows a mark

#### Scenario: A refused status after a reroot leaves no old mark
- **WHEN** the tree shows marks and its root changes to a directory whose status the host refuses
- **THEN** no row shows a letter or a dot

#### Scenario: A filter driver of the repository's own file
- **WHEN** the configuration check lists `filter.x.clean` from the repository's own file
- **THEN** no status runs and no row shows a mark, while the same key from the user's global file changes nothing

### Requirement: The tree opens at clamp(cols - 87, 24, 36) cells
With no `plugin.explorer.width` above 0, the tree window SHALL open at clamp(cols - 87, 24, 36) cells plus the layout's 1-cell edge, so the file window keeps room for its code; a positive `plugin.explorer.width` SHALL win, and so SHALL a positive `option.layout.left_width` (or `right_width` at the right).

#### Scenario: The width follows the screen
- **WHEN** `<leader>e` is pressed at 80, 120, and 160 columns with no width set
- **THEN** the tree window is 24, 33, and 36 cells wide and the file window starts at columns 25, 34, and 37

#### Scenario: An explicit width wins
- **WHEN** the configuration sets `plugin.explorer.width 30` and `<leader>e` is pressed at 120 columns
- **THEN** the tree window is 30 cells wide

### Requirement: The cursor row is the explorer's marked row
The tree SHALL draw its cursor row, while the tree has the focus and the row holds an entry, as a list's selected row: the bar glyph in its first cell (col 0) in PmenuMarkSel, the selection fill over the whole panel row, the sidebar's edge cell included, and the label in PmenuLabelSel, bold, for a file, in PmenuSel, regular, for a folder. The icon and the git letter SHALL lose their colour to the label. An empty-folder sentence and a tree out of focus SHALL take no bar and no fill. The text of a tree line SHALL leave its marker column blank, and the current file's line SHALL be marked with `mark_scratch_row` only.

#### Scenario: The cursor row takes the bar, the fill, and a bold file label
- **WHEN** the tree is focused with its cursor on a file at 80, 120, and 160 columns
- **THEN** col 0 of the row is the bar in PmenuMarkSel, the cells to the edge cell are PmenuLabelSel on the sidebar layer, and the code window takes none of it

#### Scenario: A folder's label stays regular on the fill
- **WHEN** the cursor stands on a folder
- **THEN** the bar and the fill are the same, the label is in PmenuSel, and the edge cell holds that fill

#### Scenario: The cursor row and the current file are one row
- **WHEN** the cursor moves onto the current file
- **THEN** that row takes the bar, the fill, and the bold label, and the row the cursor left has none of them

### Requirement: The current file keeps only a bright name
While the cursor stands on another row, or the tree is out of focus, the row of the current file SHALL draw no bar, no fill, and no bold: the cells of its text in the plain group SHALL take SidebarProject, the head's bright group, the icon and the git letter keeping their colour. With the cursor on that row, the cursor row's rule SHALL apply.

#### Scenario: The current file keeps only a bright name
- **WHEN** the tree is open on b.rb and the cursor is on a.md, or the tree is out of focus
- **THEN** the cells of the name b.rb are SidebarProject on the sidebar layer, col 0 is blank, and no cell of the row holds a selection fill

### Requirement: The cursor row stays visible in light at 256 colors
In every light palette at 256 colors the selection fill of the cursor row SHALL differ from the sidebar's tone by at least two gray steps (20 or more on a channel, of the colors shown).

#### Scenario: The cursor row stays visible in light at 256 colors
- **WHEN** the tree's cursor row is drawn in carat-light, carat-blue, one_light, and light_plus at 256 colors
- **THEN** its fill and the sidebar's tone are 20 or more apart on a channel

### Requirement: A cut name ends in one shape

A name the tree cuts, with or without a git mark after it, SHALL end in the dim cut mark right after its last kept character, the blanks that cut left at its end trimmed first, and a mark SHALL stand in the last cell of its row after one blank.

#### Scenario: A name cut at a blank keeps no blank before the mark

- **WHEN** a name is cut where its last kept character is a blank
- **THEN** the row shows the name's kept text, the dim cut mark right after it, and no blank between them

#### Scenario: A long name with no git mark is cut

- **WHEN** a name is longer than the row
- **THEN** the row ends in the dim cut mark after the name's kept characters
