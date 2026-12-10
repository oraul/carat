# buffer-list Specification

## Purpose
The buffer list is the set of buffers the editor keeps, each with a stable number: which buffers it holds, how they are listed with `:ls`, how a window moves through them, and how one is deleted.

## Requirements

### Requirement: File buffers stay listed until deleted
A file buffer SHALL stay in the buffer list, hidden, with its text and its changes, when no window shows it any more, whether a window closed, `:e` showed another file, or a buffer command switched away; it SHALL leave the list only through `:bd`. A plugin's scratch buffer SHALL still leave the list when no window shows it.

#### Scenario: Leaving a clean buffer keeps it listed
- **WHEN** the editor starts on "a.txt" and ":e b.txt" is run
- **THEN** ":ls" lists "a.txt" as buffer 1, hidden, and "b.txt" as buffer 2, current

#### Scenario: Closing a window keeps its clean buffer
- **WHEN** ":sp b.txt" is run and the new window is closed with `<C-w>c`
- **THEN** "b.txt" is still listed, hidden

### Requirement: Buffer numbers are stable
Every buffer SHALL keep the number it received when it first entered the list for as long as the editor runs, and no other buffer SHALL receive it. When a file is opened over the unnamed, empty, unmodified buffer of a window that is the only one showing it, the file's buffer SHALL take that buffer's number and the empty buffer SHALL leave the list, so the file opened at startup is buffer 1.

#### Scenario: The empty startup buffer is reused
- **WHEN** the editor starts without a file and ":e a.txt" is run
- **THEN** ":ls" lists only "a.txt", as buffer 1

#### Scenario: A deleted number is not given again
- **WHEN** "a.txt" is buffer 1, ":bd" leaves an empty buffer 2, and ":e b.txt" is run over it
- **THEN** ":ls" lists only "b.txt", as buffer 2

### Requirement: A buffer shown again gets its cursor back
When a window stops showing a buffer, the buffer SHALL remember the window's cursor position, and when a window shows that buffer again through `:e`, `:b`, `:bn`, `:bp`, `:bN`, or `:bd`, the cursor SHALL return there, kept inside the text.

#### Scenario: Back to the remembered line
- **WHEN** on "a.txt" the cursor is moved to line 3, ":e b.txt" is run, and ":b 1" is run
- **THEN** the window shows "a.txt" with the cursor on line 3

### Requirement: Listing the buffers
`:ls`, `:buffers`, and `:files` SHALL list the listed file buffers in list order, one line each: the number right-aligned in three columns, five flag columns, a space, the name in double quotes (the path, a scratch buffer's title, or `[No Name]`), spaces up to display column 40 (at least one), and `line N`. N SHALL be the current window's cursor line for the current buffer and, for another buffer, the line where a window last left it, 1 when none has.

#### Scenario: One buffer
- **WHEN** the editor is on "a.txt" with the cursor on line 1 and ":ls" is run
- **THEN** the message is `  1 %a   "a.txt"                        line 1`

### Requirement: The flags of the buffer listing
The five flag columns of a listing line SHALL be `u` for a buffer that is not listed, else a space; `%` for the buffer of the current window, else a space; `a` for a buffer some window shows, else `h`; `=` for a read-only buffer, else a space; and `+` for a modified file buffer, else a space. With a bang the plugins' scratch buffers SHALL be listed too, flagged `u`.

#### Scenario: Hidden and modified buffers
- **WHEN** "x" is pressed on "a.txt", ":sp b.txt" is run, "x" is pressed there, `<C-w>c` closes that window, and ":ls" is run
- **THEN** the "a.txt" line carries `%a +` and the "b.txt" line `h +`

#### Scenario: Scratch buffers with the bang
- **WHEN** a plugin's side window is open and ":ls!" is run
- **THEN** its scratch buffer is listed with `u` in the first flag column and its title as the name, and ":ls" without the bang leaves it out

#### Scenario: A read-only buffer in the listing
- **WHEN** `gd` showed the read-only buffer of `/gems/c.rb` and ":ls" is run
- **THEN** its line carries `%a=` and the `a.rb` line `h` with a space in the fourth column

### Requirement: Filtering the buffer listing
An argument to `:ls` SHALL keep only the buffers that match every one of its flag characters: `u` the unlisted ones, `+` the modified ones, `a` the shown ones, `h` the hidden ones, `%` the current one, `=` the read-only ones, and `#`, `-`, `x`, `R`, `F`, and `?` none, since no buffer is alternate, unmodifiable, unreadable, or a terminal. Other characters SHALL be ignored.

#### Scenario: Filtered by a flag
- **WHEN** "a.txt" and a hidden "b.txt" are listed and ":ls h" is run
- **THEN** only the "b.txt" line is shown

#### Scenario: Filtered by the read-only flag
- **WHEN** `gd` showed the read-only buffer of `/gems/c.rb` over `a.rb` and ":ls =" is run
- **THEN** only the `c.rb` line is shown

### Requirement: Moving through the buffer list
`:bn`, `:bnext`, `:bp`, `:bprevious`, `:bN`, and `:bNext` SHALL show in the current window the next or the previous listed file buffer, wrapping at the ends, or the Nth one after or before with a number argument, 0 staying. `:b N` and `:buffer N` SHALL show buffer number N, and `:b` alone SHALL stay. Showing the buffer already shown SHALL change nothing.

#### Scenario: Next and previous wrap
- **WHEN** "a.txt", "b.txt", and "c.txt" are listed in that order, "c.txt" is current, and ":bn" is run
- **THEN** the window shows "a.txt", and ":bp" then shows "c.txt" again

#### Scenario: A count
- **WHEN** "a.txt", "b.txt", and "c.txt" are listed, "a.txt" is current, and ":bn 2" is run
- **THEN** the window shows "c.txt"

#### Scenario: By number
- **WHEN** "a.txt" is buffer 1 and "b.txt" buffer 2 is current and ":b 1" is run
- **THEN** the window shows "a.txt"

### Requirement: Refusals of the buffer switch
With `option.hidden` off, a switch from a modified file buffer SHALL be refused with "E37: No write since last change (add ! to override)" unless the bang is given, which keeps it hidden with its changes. A number of no listed file buffer SHALL report "E86: Buffer N does not exist", no listed file buffer at all "E85: There is no listed buffer", an argument to `:bn`, `:bp`, or `:bN` that is not a number "E488: Trailing characters: arg", and `:b name` "Not implemented: :buffer name".

#### Scenario: A missing number
- **WHEN** ":b 9" is run with two buffers
- **THEN** the message is "E86: Buffer 9 does not exist" and the window keeps its buffer

#### Scenario: Refused on a modified buffer
- **WHEN** `option.hidden` is off, "x" is pressed on "a.txt" with "b.txt" listed and ":bn" is run
- **THEN** the message is "E37: No write since last change (add ! to override)" and the window keeps "a.txt"

#### Scenario: Forced switch keeps the changes hidden
- **WHEN** "x" is pressed on "a.txt" with "b.txt" listed and ":bn!" is run
- **THEN** the window shows "b.txt" and ":ls" lists "a.txt" as hidden and modified

#### Scenario: A modified buffer is left hidden under hidden
- **WHEN** `option.hidden` is on, "x" is pressed on "a.txt" with "b.txt" listed, and ":bn", ":bp", ":bN", or ":b 2" is run
- **THEN** the window shows the other buffer with no message and ":ls" lists "a.txt" as hidden and modified

### Requirement: Deleting a buffer from the list
`:bd`, `:bdelete`, `:bd N`, and `<leader>bd` SHALL remove the current buffer or buffer N from the list. Under `option.gt buffers` every window showing it SHALL stay and show the next listed file buffer, or the one before, or a new empty buffer when none is left, side windows untouched. Under `option.gt tabpages` those windows SHALL close, but the current window while it is the last one, and the last file window of a tab page beside side windows, SHALL stay and show that replacement.

#### Scenario: Delete the current buffer
- **WHEN** "a.txt" and "b.txt" are listed, "a.txt" is current in the only window, and ":bd" is run
- **THEN** the window shows "b.txt" and ":ls" lists only "b.txt"

#### Scenario: Delete the last buffer
- **WHEN** only "a.txt" is listed and ":bd" is run
- **THEN** the window shows an empty unnamed buffer numbered 2 and ":ls" lists only it

#### Scenario: Delete a hidden buffer by number
- **WHEN** "a.txt" is buffer 1, hidden, "b.txt" is current, and ":bd 1" is run
- **THEN** the window still shows "b.txt" and ":ls" lists only "b.txt"

#### Scenario: Delete keeps the windows showing the buffer
- **WHEN** ":sp b.txt" is run, `<C-w>j` moves to "a.txt", and ":bd 2" is run
- **THEN** both windows remain, each showing "a.txt"

#### Scenario: Delete in a split keeps the window
- **WHEN** ":sp b.txt" is run and ":bd" is run in the new window
- **THEN** both windows remain, each showing "a.txt"

#### Scenario: Delete closes the windows showing the buffer
- **WHEN** `option.gt tabpages` is set, ":sp b.txt" is run, `<C-w>j` moves to "a.txt", and ":bd 2" is run
- **THEN** one window remains, showing "a.txt"

#### Scenario: Delete in a split closes the window
- **WHEN** `option.gt tabpages` is set, ":sp b.txt" is run, and ":bd" is run in the new window
- **THEN** one window remains, showing "a.txt"

#### Scenario: Delete beside the explorer keeps every file window
- **WHEN** "alpha.txt" and "beta.txt" are listed, the explorer is open beside tab page 1's file window showing "alpha.txt", a second tab page shows "alpha.txt", and ":bd" is run on "alpha.txt"
- **THEN** the explorer and both file windows remain, each file window showing "beta.txt"

#### Scenario: Delete the last buffer beside the explorer
- **WHEN** the explorer is open beside the file window of the only listed buffer and ":bd" is run there
- **THEN** the explorer and the file window remain, the file window showing a new empty buffer, and `<leader>e` then closes the explorer without E444

#### Scenario: Delete under tab pages keeps the last file window beside the explorer
- **WHEN** `option.gt tabpages` is set, the explorer is open beside the file window of "a.md", "b.rb" is listed, and ":bd" is run there
- **THEN** the explorer and the file window remain, the file window showing "b.rb"

### Requirement: Refusals of the buffer delete
A modified buffer SHALL be refused with "E89: No write since last change for buffer N (add ! to override)" unless the bang is given, which discards its changes. A number of no listed file buffer, and a plugin's scratch buffer, SHALL report "E516: No buffers were deleted: " followed by the command as typed; a name argument SHALL answer "Not implemented: :bdelete name".

#### Scenario: Refused on a modified buffer
- **WHEN** "x" is pressed on "a.txt" and ":bd" is run
- **THEN** the message is "E89: No write since last change for buffer 1 (add ! to override)" and "a.txt" stays listed

#### Scenario: A missing number
- **WHEN** ":bd 9" is run
- **THEN** the message is "E516: No buffers were deleted: bd 9"

### Requirement: A buffer a jump left is unlisted
A buffer that lost its tab to a jump SHALL be unlisted as in Neovim: loaded, with its number and cursor, left out of `:ls` and of `:bn`, `:bp`, and the buffer `:bd` shows next; `:ls!` SHALL show it with `u` in the first flag column, and the `u` filter SHALL keep it. Opening it again by any command, `:b N` included, SHALL list it again with its tab.

#### Scenario: The listing hides an unlisted buffer and the bang shows it
- **WHEN** `gd` went from `a.rb` to `/project/b.rb` and `:ls`, then `:ls!`, are run
- **THEN** `:ls` lists only `b.rb`, and `:ls!` also lists `a.rb` as buffer 1 flagged `u` and `h`

#### Scenario: :bn skips an unlisted buffer
- **WHEN** `gd` went from `a.rb` to `/project/b.rb` and `:bn` is run
- **THEN** `b.rb` stays current

#### Scenario: :b N lists an unlisted buffer again
- **WHEN** `gd` went from `a.rb` to `/project/b.rb` and `:b 1` is run
- **THEN** `a.rb` is current and the tabs are `b.rb` then `a.rb`

### Requirement: Moving to the first and the last buffer
`:bf`, `:bfirst`, `:br`, and `:brewind` SHALL show the first listed file buffer in the current window, and `:bl` and `:blast` the last one, with the rules of the buffer switch (a modified buffer left hidden under `option.hidden`, E37 without the bang when it is off, E85 with no listed file buffer); showing the buffer already shown SHALL change nothing.

#### Scenario: First and last
- **WHEN** "a.txt", "b.txt", and "c.txt" are listed in that order, "b.txt" is current, and ":bfirst" is run
- **THEN** the window shows "a.txt", and ":blast" then shows "c.txt"

#### Scenario: Rewind is first
- **WHEN** "a.txt" and "b.txt" are listed and "b.txt" is current and ":br" is run
- **THEN** the window shows "a.txt"

#### Scenario: First refused on a modified buffer
- **WHEN** `option.hidden` is off, "x" is pressed on "b.txt" with "a.txt" listed first and ":bfirst" is run
- **THEN** the message is "E37: No write since last change (add ! to override)" and the window keeps "b.txt"

#### Scenario: First and last leave a modified buffer hidden
- **WHEN** `option.hidden` is on, "x" is pressed on "b.txt" with "a.txt" listed first, and ":bfirst" is run, then "x" is pressed and ":blast" is run
- **THEN** the window shows "a.txt", then "b.txt", with no message

### Requirement: Control characters in a buffer's name

A control character in a buffer's name (a C0 control or DEL) SHALL be shown in caret notation, `^` and the character 64 above it (`^J` for a newline, `^?` for DEL), in the `:ls` listing and in the E162 refusal of quitting, so no name breaks either message into lines.

#### Scenario: A newline in a name in the listing

- **WHEN** the editor is on a file whose name is "x" followed by a newline and "y.txt" and ":ls" is run
- **THEN** the message is one line naming "x^Jy.txt"

#### Scenario: A newline in a name in E162

- **WHEN** that buffer is modified and ":qa" is run
- **THEN** the editor stays and the message is "E37: No write since last change" and "E162: No write since last change for buffer "x^Jy.txt"" on two lines

### Requirement: The startup buffer leaves once a file opens elsewhere
Under `option.gt buffers`, the unnamed, empty, unmodified buffer the editor starts with SHALL leave the list, the top row, and `:ls` as soon as a file opens in another window or tab page, every window that showed it showing the opened file. A file opened over it in its own window SHALL take its number, as before.

#### Scenario: A file opened in a tab page retires the startup buffer
- **WHEN** the editor starts with no file and ":tabe alpha.txt" is run
- **THEN** no "[No Name]" tab is in the top row and ":ls" lists only "alpha.txt"

#### Scenario: A file opened in a split retires the startup buffer
- **WHEN** the editor starts with no file and ":sp alpha.txt" is run
- **THEN** both windows show "alpha.txt" and ":ls" lists only "alpha.txt"

#### Scenario: Under tab pages the startup buffer stays
- **WHEN** `option.gt tabpages` is set, the editor starts with no file, and ":tabe alpha.txt" is run
- **THEN** ":ls" lists the unnamed buffer and "alpha.txt"

### Requirement: A buffer switch from a side window acts on the file window
A buffer switch (`gt` and `gT` under `option.gt buffers`, `:bn`, `:bp`, `:b N`, Ctrl-^, the leader and bracket buffer keys) run with the focus in a side window SHALL show the buffer in the tab page's file window, the previously used window when it shows a file, else the first file window, and focus it; the side window SHALL keep its buffer, and a refused switch SHALL leave the focus there and the tab page's previous window as it was.

#### Scenario: gt from the explorer moves the file window's buffer tab
- **WHEN** "alpha.txt" and "beta.txt" are listed, the explorer is open beside the file window showing "alpha.txt", the focus is in the explorer, and "gt" is typed
- **THEN** the explorer is still open and the focused file window shows "beta.txt"

#### Scenario: gT from the explorer moves the file window's buffer tab
- **WHEN** "alpha.txt" and "beta.txt" are listed, the explorer is open beside the file window showing "alpha.txt", the focus is in the explorer, and "gT" is typed
- **THEN** the explorer is still open and the focused file window shows "beta.txt"

#### Scenario: :bn and :bp from the explorer switch the file window
- **WHEN** "alpha.txt" and "beta.txt" are listed, the explorer is open beside the file window showing "alpha.txt", the focus is in the explorer, and ":bn" is run, then the focus returns to the explorer and ":bp" is run
- **THEN** the file window shows "beta.txt" and then "alpha.txt", and the explorer stays open

#### Scenario: A refused switch from a side window keeps the previous window
- **WHEN** a reading view and a file window are open beside the explorer, the explorer is focused from the reading view, and ":b 99" is run
- **THEN** the message is "E86: Buffer 99 does not exist", the focus stays in the explorer, and `<C-w>p` goes back to the reading view

### Requirement: A buffer switch with no file window is refused
With no file window in the tab page, a buffer switch from a side window SHALL leave the side window's buffer and SHALL show "No file window to show the buffer in".

#### Scenario: A switch from a lone side window is refused
- **WHEN** only the explorer is left in the tab page and ":bn" is run in it
- **THEN** the explorer keeps its buffer and the message is "No file window to show the buffer in"

### Requirement: A buffer switch outside a side window acts on the focused window
A side window is a window of the tab page's sidebar or panel showing a plugin's view, such as the explorer; a window showing a reading view is not one. A buffer switch run in any window that is not a side window SHALL act on that window, alone or beside other windows.

#### Scenario: Buffer switches from a lone reading view act on its window
- **WHEN** the only window shows the reading view of "notes.md" and ":bn", ":bp", ":b N", Ctrl-^, or "gt" is run
- **THEN** that window shows the buffer the command names, it stays the only window, and no message shows

#### Scenario: Buffer switches from a reading view in a split act on the focused window
- **WHEN** the reading view of "notes.md" is focused in a split beside a window showing "alpha.txt" and ":bn", ":bp", ":b N", Ctrl-^, or "gt" is run
- **THEN** the focused window shows the buffer the command names and the other window still shows "alpha.txt"

### Requirement: The hidden option decides whether a switch leaves a modified buffer
The global option `hidden` (`hid`), a flag read from the `option.hidden` line and set by `:set`, SHALL be on by default. When it is on, `:e` of another file and every buffer switch (`:b`, `:bn`, `:bp`, `:bN`, `:bfirst`, `:blast`, Ctrl-^, `gt`, `gT`) SHALL leave a modified file buffer hidden with its changes; when it is off they SHALL refuse it with E37 unless the bang is given. ":qa" SHALL still name a hidden modified buffer with E37 and E162.

#### Scenario: A hidden modified buffer is named when quitting
- **WHEN** `option.hidden` is on, "x" is pressed on "a.txt", ":e b.txt" is run, and ":qa" is run
- **THEN** the editor stays, the message is "E37: No write since last change" and "E162: No write since last change for buffer "a.txt"" on two lines, and the window shows "a.txt"

#### Scenario: Hidden is on by default
- **WHEN** no configuration line sets `option.hidden`
- **THEN** the option is on

### Requirement: The recent files are absolute paths
The buffer list SHALL keep the recent files as absolute paths, most recent first, at most 100, each file once: the path of a file shown in a window is resolved against the working directory it was opened in, so a later change of the working directory never renames it.

#### Scenario: The recent files keep absolute paths
- **WHEN** files are shown in a window under different working directories, one by a path that is already absolute and one by a `./` path
- **THEN** the recent files hold each as the normalized absolute path of the directory it was opened in, and a path shown with no working directory known as given

### Requirement: The recent files are kept between runs
The editor SHALL write the recent files to a state file, `.local/state/carat/recent_files` under the home directory, one path per line, when it ends, creating the directories above it, and SHALL read it when it starts, adding its paths after the files the run has already shown, up to the bound. The state file SHALL never be read from or written to the project directory, and with no home directory nothing SHALL be read or written.

#### Scenario: The recent files take the paths an earlier run kept
- **WHEN** the paths an earlier run kept are restored after the files this run showed
- **THEN** the list holds this run's files first, then the earlier paths normalized, each once

#### Scenario: The recent files stay bounded across restarts
- **WHEN** a state file holds 150 paths and the editor opens one file and ends
- **THEN** the state file holds 100 paths, the opened file first and the oldest dropped

### Requirement: The state file is untrusted and its failures are silent
A missing file, a file that is not a regular file or holds more than 1 MiB, and a line that is not a usable path (not absolute, over 4096 bytes, not UTF-8, or holding a control character) SHALL read as no paths. A file or directory that cannot be made or written SHALL be skipped without a message or a failure of the editor.

#### Scenario: A missing or unreadable state file is read as empty
- **WHEN** the editor starts with no state file, with a directory in its place, with no home directory, or with a file of relative paths, paths holding control characters, empty lines, and repeats
- **THEN** only the usable paths, if any, join the recent files and the editor starts as usual

#### Scenario: A state file that cannot be written does not stop the editor
- **WHEN** the editor ends with the state file unwritable or a directory above it a file
- **THEN** nothing is written, no message or error follows, and the file that was in the way is unchanged

### Requirement: The state file is private to the user and never written through a link
The editor SHALL make each directory it creates for the state file with mode 0700 and write the state file as a new file of mode 0600 beside it, replaced over the state file by a rename, so a link is never written through. A leftover at the temporary path SHALL be removed first, and a temporary file whose rename failed SHALL not be left.

#### Scenario: The state file and its directories are private to the user
- **WHEN** the editor ends after opening a file with no state directory under the home directory
- **THEN** the state file and each directory made for it are readable by their owner alone, a directory that was already there keeps its mode, and no temporary file stays

#### Scenario: The state file is written without following a link
- **WHEN** the editor ends with a link at the state file's path, or at the temporary path beside it, leading to another file
- **THEN** the state file is a new regular file holding the list, the other file keeps its text, and no temporary file stays

### Requirement: A buffer keeps the directory it was opened in
A file buffer SHALL carry the working directory it was opened in, and the recent files SHALL resolve its path against that directory whenever a window shows it, so a buffer shown again after the working directory changed is recorded under the path it had.

#### Scenario: A buffer shown again after a directory change keeps its path
- **WHEN** "lib/alpha.rb" is opened in "/p", the working directory becomes "/q", "x.rb" is opened, and "lib/alpha.rb" is edited again
- **THEN** the recent files hold "/p/lib/alpha.rb" first, then "/q/x.rb"
