# Backlog: carat/use_cases/actions/file_handler.rb

## An unknown file action variant writes every buffer and quits

- Where: `carat/use_cases/actions/file_handler.rb` line 37: removing `file.find` turned the case's `else` into the `:write_all` branch. Periodic quality at 186ddfb, blocking, queued in `periodic-blockers-b`.
- Why it matters: a new or misspelled variant registered in `self.register` silently writes every buffer and quits; a latent correctness defect.
- Fix outline: restore `when :write_all then write_quit_all(state)` and let no variant fall through to it, with a row.
- Category: editor
- Added: 2026-11-10
