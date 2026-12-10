# language-server Specification

## Purpose
The language server client: which server runs for a buffer, what it is told about the documents, its states on the bar, its diagnostics as values, its restart, and the limits on what it may send.

## Requirements

### Requirement: A server starts for the current buffer's language
When the editor is idle, the current buffer's file type names a `language.<name>.lsp` command, and the working directory is, or is under, a root of `language.trusted_roots`, the editor SHALL start that command once and send it `initialize`, then `initialized` when it answers. A command that cannot start SHALL leave the `lsp` slot empty and SHALL try it again only on `:LspStart` or `:LspRestart`. No key SHALL wait on a server: messages are read and sent only when no key is waiting.

#### Scenario: Opening a Ruby file starts ruby-lsp
- **WHEN** `a.rb` is opened in a directory under a trusted root and the editor is idle
- **THEN** `ruby-lsp` is started, an `initialize` request is sent, and the slot reads "ruby-lsp starting"

#### Scenario: A missing command leaves the slot empty
- **WHEN** `a.rb` is opened and `ruby-lsp` cannot be started
- **THEN** the slot is empty and later idle ticks start nothing

#### Scenario: A text file starts nothing
- **WHEN** `a.txt` is opened and the editor is idle
- **THEN** no server is started

### Requirement: An untrusted directory starts no server on its own
A language server runs the project's own code, so in a working directory under no root of `language.trusted_roots` the editor SHALL NOT start a server on its own; the `lsp` slot SHALL read the command's name followed by "untrusted :LspStart".

#### Scenario: An untrusted directory spawns nothing
- **WHEN** `a.rb` is opened in a directory no `language.trusted_roots` line names and the editor is idle
- **THEN** no process is started and the slot reads "ruby-lsp untrusted :LspStart"

### Requirement: Only the user names the trusted roots
`language.trusted_roots` SHALL be read from the defaults and the user file only; a project file's line SHALL be reported and ignored, and no root is shipped. A root SHALL be an absolute path, or a `~/` path under the home directory, without a `.` or `..` segment; any other word SHALL name no root.

#### Scenario: A project file cannot trust its own directory
- **WHEN** the project's `.caratrc` holds `language.trusted_roots /project` and `a.rb` is opened in `/project`
- **THEN** the line is reported, no process is started, and the slot reads "ruby-lsp untrusted :LspStart"

#### Scenario: A sibling sharing a root's prefix is not under it
- **WHEN** the user file trusts `/project` and `a.rb` is opened in `/projectx`
- **THEN** no process is started

### Requirement: :LspStart starts the current buffer's server
`:LspStart` SHALL start the current buffer's server when none runs for its file type, a crashed or stopped server counting as none, whether or not the directory is trusted, and SHALL leave a running server alone. With no server configured for the current buffer it SHALL report so; arguments SHALL be refused.

#### Scenario: :LspStart in an untrusted directory
- **WHEN** `a.rb` is opened in an untrusted directory and `:LspStart` is entered
- **THEN** `ruby-lsp` is started and the slot reads "ruby-lsp starting"

#### Scenario: :LspStart after a crash
- **WHEN** the server of `a.rb` ended on its own and `:LspStart` is entered
- **THEN** a new `ruby-lsp` process is started and the slot reads "ruby-lsp starting"

#### Scenario: :LspStart on a text file
- **WHEN** `b.txt` is the current buffer and `:LspStart` is entered
- **THEN** "No language server for this buffer" is shown and nothing is started

### Requirement: The server is told about the documents
Once the server has answered `initialize`, the editor SHALL send `textDocument/didOpen` for each buffer with a path under the working directory whose file type is the server's, `textDocument/didChange` with a higher version at an idle tick after the buffer changed, `textDocument/didSave` after it was written, and `textDocument/didClose` when its buffer is closed or renamed. A buffer whose path, its `.` and `..` segments resolved, lies outside the working directory SHALL never be sent.

#### Scenario: Open, change, save, close
- **WHEN** `a.rb` is open with a server announcing sync kind 1 ready, `x` deletes a character, `:w` writes it, and `:bd` closes it, each followed by an idle tick
- **THEN** the server received `didOpen` with version 1, `didChange` with the new text and version 2, `didSave`, and `didClose`, in that order

#### Scenario: A file outside the working directory is never opened on the server
- **WHEN** a server runs for `/project` and a Ruby file outside it, named by an absolute path or by a relative path climbing out with `..`, is opened and edited, each followed by an idle tick
- **THEN** the server is sent nothing about that file, while a Ruby file under `/project` named with a `..` segment is opened on it

### Requirement: The slot shows the server's state
The `lsp` slot SHALL show the server's name and one dot after it, colored by the state: ready, starting or indexing (while a `$/progress` report runs), stopped, crashed, or untrusted. A crash SHALL add "crashed :LspRestart" after the dot and an untrusted directory "untrusted :LspStart". The slot's label SHALL keep the state's words and the percent SHALL show on the progress segment. The name SHALL be the server's reported name, or the command's first word.

#### Scenario: Indexing shows a percent
- **WHEN** the server reports progress begin and then 42 percent
- **THEN** the slot's label reads "ruby-lsp indexing 42%" and "ruby-lsp" after the progress ends, the bar drawing the dot in the starting color while the progress segment shows the percent

#### Scenario: A crash names the restart command
- **WHEN** the server's output ends without a shutdown
- **THEN** the slot's label reads "ruby-lsp crashed :LspRestart" and the bar draws the dot and the hint in the error group

### Requirement: :LspRestart restarts the servers
`:LspRestart` SHALL stop every server, forget commands that could not start, and start the current buffer's server again, which reopens its documents once it answers. With no server configured for the current buffer it SHALL report so.

#### Scenario: Restart after a crash
- **WHEN** the server crashed and `:LspRestart` is entered
- **THEN** a new server is started and the slot reads "ruby-lsp starting"

### Requirement: Diagnostics are kept as values
The editor SHALL keep the diagnostics of each `textDocument/publishDiagnostics` notification as row, column, severity, and message per file, replacing that file's earlier ones, at most 1,000 per file, each message at most 500 bytes with control characters removed.

#### Scenario: Diagnostics replace the file's earlier ones
- **WHEN** the server publishes two diagnostics for `a.rb` and then one
- **THEN** `a.rb` has the one diagnostic, with its row, column, severity, and message

### Requirement: Server output cannot harm the editor
A frame header over 1 KiB or a body over 8 MiB SHALL end the server as crashed. A body that is not JSON, or nests deeper than 64, SHALL be dropped without stopping the editor. Text the server sends SHALL reach the screen with its control characters removed, and bytes that are not UTF-8 SHALL be read and written as U+FFFD. The editor SHALL send `shutdown` and `exit` when it ends and SHALL NOT wait for an answer.

#### Scenario: Malformed JSON is dropped
- **WHEN** the server sends a body that is not JSON and then a valid result
- **THEN** the editor keeps running and the valid result is handled

#### Scenario: An escape sequence in the name is stripped
- **WHEN** the server reports its name as "evil" followed by an escape sequence
- **THEN** the slot shows the name without the escape character

### Requirement: Diagnostics are drawn as signs
After a server publishes diagnostics for a file, each buffer of that file SHALL show, at the next idle tick, a sign on each row with a diagnostic: the `error`, `warning`, `info`, or `hint` icon of the icon set, the most severe when several share a row. The sign SHALL win over a plugin's sign on the row, move with the lines as the buffer is edited, and be replaced by the next publish.

#### Scenario: Signs on the published rows
- **WHEN** the server publishes an error on row 0 and a hint on row 1 of a two-line `a.rb` with the ascii icons
- **THEN** row 0 of the window starts with "X " and row 1 with "? " before the line numbers

#### Scenario: The most severe sign on a shared row
- **WHEN** a hint and a warning are published for the same row
- **THEN** the row shows the warning's icon

#### Scenario: Signs follow an edit
- **WHEN** a line is inserted above a row with a diagnostic
- **THEN** the sign and the row's message move down with the row

#### Scenario: An empty publish clears the signs
- **WHEN** the server publishes no diagnostics for a file that had some
- **THEN** its buffer shows no sign column

### Requirement: The bar counts the current buffer's diagnostics
At each idle tick the bar's diagnostics slot SHALL show the counts of errors, warnings, infos, and hints published for the current buffer's file, and SHALL take no cells when it has none.

#### Scenario: Counts after a publish
- **WHEN** the server publishes two errors and one warning for the current buffer
- **THEN** the bar shows the error count 2 and the warning count 1

#### Scenario: Another buffer has its own counts
- **WHEN** the current buffer becomes one with no diagnostics
- **THEN** the slot takes no cells

### Requirement: A diagnostic message is one bounded line
A diagnostic message SHALL be drawn with each line feed, carriage return, and tab turned into a space, every other control character removed, at most 500 bytes, and cut at the window's right edge with `…`.

#### Scenario: A message of two lines
- **WHEN** the server publishes the message "expected end\nfound EOF" with an escape sequence after it
- **THEN** the cursor line shows "expected end found EOF" followed by the sequence without its escape character, after its code (`editor_lsp`)

### Requirement: A restart clears the drawn diagnostics
`:LspRestart`, and `:LspStart` after the server crashed or stopped, SHALL remove the signs and the counts of the diagnostics of the restarted file type until the new server publishes.

#### Scenario: Restart clears the signs
- **WHEN** a buffer shows a diagnostic sign and ":LspRestart" is run
- **THEN** the buffer shows no sign column and the slot no counts

### Requirement: A failed initialize leaves the server not ready
When a server answers `initialize` with an error, or without a result object, the editor SHALL NOT mark it ready: it SHALL stop the server, the `lsp` slot SHALL name the restart as for a crash, and no `initialized` notification, document, or completion request SHALL be sent to it.

#### Scenario: An initialize error
- **WHEN** ruby-lsp answers `initialize` with an error and the editor is idle
- **THEN** the slot shows the crash and names `:LspRestart`, and nothing after `initialize` was sent to the server

### Requirement: Server messages as notifications

A `window/showMessage` notification from a server SHALL show its message as a notification: type 1 as an error, 2 as a warning, and 3, 4, or any other value as info. The message SHALL be cut to one line of at most 200 bytes with control characters and escape sequences removed, and kept in the message history.

#### Scenario: An error from the server

- **WHEN** the server sends `window/showMessage` with type 1 and message `Bundle failed`
- **THEN** an error notification `Bundle failed` shows at the top right and `:messages` lists `Bundle failed`

#### Scenario: Control characters are removed

- **WHEN** the server sends a message holding an escape character and a newline
- **THEN** the notification shows it on one line without the escape character

### Requirement: Server progress on the status bar

A `$/progress` report of the current buffer's server SHALL fill the progress segment: `begin` with its `title`, `message`, and `percentage`, `report` with its `message` and `percentage`, keeping the title and the last percent. The segment SHALL go when every begun report has ended or the server stops or crashes.

#### Scenario: Indexing with a title

- **WHEN** the server begins progress titled `Indexing` and reports 42 percent with the message `3/7 files`
- **THEN** the progress segment reads `Indexing 3/7 files` followed by a bar of four done cells, and the segment goes after the end

### Requirement: A buffer without a path is never sent to the server

A buffer that has no path (a `:new` buffer, a pinned docs split, a plugin's scratch buffer) SHALL never be opened, changed, saved, or closed on a language server and SHALL never be the document of a completion, hover, or signature help request, even when its file type is one a running server serves. A publish SHALL draw nothing on such a buffer. None of these SHALL stop the editor. Once the buffer is written to a name, it SHALL be opened on the server like any other file of its type.

#### Scenario: A pathless buffer is never opened on the server

- **WHEN** ruby-lsp runs, the user types `:new`, `:set filetype=ruby`, and `ifoo<Esc>`, and idle ticks pass
- **THEN** no message is sent to the server and the editor keeps running

#### Scenario: A word typed in a pathless buffer asks no completion

- **WHEN** ruby-lsp completes, the user types `:new`, `:set filetype=ruby`, and `ifoo` in insert mode, and the debounce passes
- **THEN** no completion request is sent and the editor keeps running

#### Scenario: K in a pathless buffer asks no hover

- **WHEN** ruby-lsp hovers, the user types `:new`, `:set filetype=ruby`, `ifoo<Esc>`, and `K`, and idle ticks pass
- **THEN** no hover request is sent and the editor keeps running

#### Scenario: An open paren in a pathless buffer asks no signature help

- **WHEN** ruby-lsp gives signature help, the user types `:new`, `:set filetype=ruby`, and `ifoo(` in insert mode, and the debounce passes
- **THEN** no signature help request is sent and the editor keeps running

#### Scenario: A publish draws nothing on a pathless buffer

- **WHEN** ruby-lsp runs, the user types `:new`, `:set filetype=ruby`, and `ifoo<Esc>`, and the server publishes diagnostics for the working directory's URI
- **THEN** the pathless buffer shows no sign and the editor keeps running

#### Scenario: A pathless buffer written to a name is opened

- **WHEN** ruby-lsp runs, the user types `:new`, `:set filetype=ruby`, `ifoo<Esc>`, and `:w c.rb`, and an idle tick passes
- **THEN** the server receives `didOpen` for `c.rb`

### Requirement: The changes follow the announced sync kind
The editor SHALL send `didChange` by the `textDocumentSync` kind of the initialize result, a number or the options object's `change`: under 2 ranged content changes, in zero-based lines and UTF-16 code unit characters, whose application in order to the text the server holds reproduces the buffer; under 1 the whole text; under 0, another value, or none no `didChange`.

#### Scenario: Incremental changes reproduce the buffer
- **WHEN** a server announcing sync kind 2 is ready and the buffer is edited by inserts, deletes, a multi-line edit, an edit on a line with non-ASCII characters, or an undo, each followed by an idle tick
- **THEN** every `didChange` carries ranges, and applying them in order to the opened text gives the buffer's text

#### Scenario: The options object announces the kind
- **WHEN** the initialize result's `textDocumentSync` is an object whose `change` is 2
- **THEN** an edit is sent as a ranged change

#### Scenario: No sync kind sends no change
- **WHEN** the server announces sync kind 0, or no `textDocumentSync`, and the buffer is edited
- **THEN** the idle tick sends no `didChange`

### Requirement: A root's command serves a working directory under its root
A `language.<name>.lsp.root ROOT COMMAND...` line SHALL name the server command of that language when the working directory is, or is under, ROOT: the words after ROOT SHALL be run as the program and its arguments, as written, with no shell. Elsewhere the language's `language.<name>.lsp` command SHALL run. When several root lines cover the directory, the later line SHALL win. ROOT SHALL follow the rule of a `language.trusted_roots` root.

#### Scenario: A root's command runs under its root
- **WHEN** the user file holds `language.ruby.lsp.root /work docker compose exec app ruby-lsp`, the working directory is `/work/app` under a trusted root, and `a.rb` is opened and the editor is idle
- **THEN** `docker` is started with the arguments `compose exec app ruby-lsp` and the slot reads "docker starting"

#### Scenario: The default command runs outside every root
- **WHEN** the user file holds `language.ruby.lsp.root /work docker compose exec app ruby-lsp`, the working directory is `/project` under a trusted root, and `a.rb` is opened and the editor is idle
- **THEN** `ruby-lsp` is started and the slot reads "ruby-lsp starting"

#### Scenario: The later root line wins
- **WHEN** the user file holds a root line for `/work` naming `docker` and a later one for `/work/app` naming `podman`, and `a.rb` is opened in `/work/app` under a trusted root
- **THEN** `podman` is started

#### Scenario: A root that is no root covers nothing
- **WHEN** the user file holds `language.ruby.lsp.root work docker compose exec app ruby-lsp` and `a.rb` is opened in `/work` under a trusted root
- **THEN** `ruby-lsp` is started

### Requirement: Quit and :LspRestart end only the server carat started
On quit and on `:LspRestart` the editor SHALL send `shutdown` and `exit` to each language server it started and end that server's process by signalling that process itself, and SHALL end no other process: not another child, not the server's process group, and not a process that took the number of a child already reaped. Ending a server while bytes for it are still being written SHALL leave the editor running.

#### Scenario: Stopping a server ends only that server
- **WHEN** two server processes run and the first is stopped
- **THEN** the first process ends and the second keeps running until it is stopped

#### Scenario: Stopping a stalled server keeps the editor running
- **WHEN** a server stops reading, more input is queued for it than its pipe holds, and it is stopped
- **THEN** its process ends, the write to it fails without ending the editor, and the next server starts and stops

#### Scenario: Quit stops only the started server
- **WHEN** ruby-lsp runs and the editor quits
- **THEN** `shutdown` and `exit` are sent and only ruby-lsp's process is stopped

#### Scenario: LspRestart stops only the old server
- **WHEN** ruby-lsp runs and `:LspRestart` is entered
- **THEN** only the old server's process is stopped and one new server is started

### Requirement: A language's server command is settled once
The editor SHALL settle whether a language names a server command, and the program it names, the first time it needs them and keep them for the session, so an idle tick while the current buffer's language has no server reads no configuration line; the full command is read when a server starts.

#### Scenario: An idle tick with no server reads no configuration line
- **WHEN** a Ruby buffer waits for `:LspStart` in an untrusted directory, so no server runs, for one idle tick, and a configuration line naming another Ruby server command is read afterward
- **THEN** the next idle tick still shows "ruby-lsp untrusted :LspStart" on the bar and starts nothing

### Requirement: A save while the server starts is sent once it is ready
A buffer written while its server starts SHALL be sent `textDocument/didSave` after its `didOpen` once the server is ready.

#### Scenario: A save while the server starts is sent once it is ready
- **WHEN** `a.rb` is opened, its server is started, `:w` writes it before the server answers `initialize`, and the server then answers
- **THEN** the server receives `didOpen` and then `didSave` for `a.rb`

### Requirement: A server that does not end when asked is killed
A server process that has not ended half a second after the editor asked it to end, on quit, `:LspRestart`, `:LspStop`, or a crash, SHALL be killed, by signalling that process itself.

#### Scenario: A server ignoring its end of input and TERM is killed
- **WHEN** a server process ignores both the end of its input and TERM, and it is stopped
- **THEN** its process ends

### Requirement: A server whose input broke takes no more input
Once writing to a server's input failed, the editor SHALL treat the server as taking no more input.

#### Scenario: A server whose input broke takes no more input
- **WHEN** a server process closes its input and a write to it fails
- **THEN** the next write to it answers that it takes no input

### Requirement: Diagnostics are kept only for opened documents
The editor SHALL keep a `textDocument/publishDiagnostics` notification only for a document it told that server is open; a publish for any other URI SHALL be dropped, so the diagnostics kept are bounded by the open files of the server's type.

#### Scenario: A publish for an unopened file is dropped
- **WHEN** ruby-lsp runs with `a.rb` open and publishes diagnostics for three URIs no buffer opened
- **THEN** no diagnostics are kept for them and only `a.rb`'s entry is kept

### Requirement: A request whose send failed is not in flight
When writing a request to a server fails, the editor SHALL treat the request as never sent: nothing SHALL be in flight for it, and the editor SHALL stop waiting on it at once instead of polling until its answer is overdue.

#### Scenario: A failed completion send leaves nothing in flight
- **WHEN** the server's input breaks and the wanted word's completion request is then written
- **THEN** the server is crashed and the editor waits on no request

### Requirement: A document whose links leave the working directory is not kept on the server
A buffer whose path has a link in it, so that the file the links lead to lies outside the working directory (both resolved), SHALL NOT be sent. A path that exists but whose links cannot be resolved SHALL be taken as outside, and one nothing is at yet SHALL be judged by its name. A document already sent whose file becomes such a link SHALL be sent no more `textDocument/didChange` or `textDocument/didSave`, and SHALL be closed.

#### Scenario: A file that becomes a link out of the project is no more sent
- **WHEN** a server runs for `/project`, `d.rb` under it is opened, and `d.rb` is then replaced by a link to a file outside `/project`, `x` deletes a character, and `:w` writes it, each followed by an idle tick
- **THEN** the server is sent no `didChange` and no `didSave` for it, and it is sent `didClose`

#### Scenario: A link whose target cannot be resolved is never opened on the server
- **WHEN** a server runs for `/project` and `dangling.rb`, a link to a file that is not there, is opened, followed by an idle tick
- **THEN** the server is sent nothing about that file
