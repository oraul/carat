## ADDED Requirements

### Requirement: A document whose links leave the working directory is not kept on the server
A buffer whose path has a link in it, so that the file the links lead to lies outside the working directory (both resolved), SHALL NOT be sent. A path that exists but whose links cannot be resolved SHALL be taken as outside, and one nothing is at yet SHALL be judged by its name. A document already sent whose file becomes such a link SHALL be sent no more `textDocument/didChange` or `textDocument/didSave`, and SHALL be closed.

#### Scenario: A file that becomes a link out of the project is no more sent
- **WHEN** a server runs for `/project`, `d.rb` under it is opened, and `d.rb` is then replaced by a link to a file outside `/project`, `x` deletes a character, and `:w` writes it, each followed by an idle tick
- **THEN** the server is sent no `didChange` and no `didSave` for it, and it is sent `didClose`

#### Scenario: A link whose target cannot be resolved is never opened on the server
- **WHEN** a server runs for `/project` and `dangling.rb`, a link to a file that is not there, is opened, followed by an idle tick
- **THEN** the server is sent nothing about that file
