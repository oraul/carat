# Backlog: carat/domain/messages.rb

## Vim messages are spelled in several files

- Where: E477 in `delete_command_handler.rb` line 34, `substitute_command_handler.rb` line 37, `global_command_handler.rb` line 35; E488 in five files; E486, E492, E32, E33, E363, E474, E939 in two or more, at b0dd342. Periodic quality. Queued in the backlog item batch.
- Why it matters: `docs/architecture.md` section 5 puts a message several use cases need in `Domain::Messages`; copies drift from Neovim's text.
- Fix outline: constants or builders in `Domain::Messages` called from every site.
- Raised again as "Eight Vim messages are spelled in more than one file": Where: `KNOWN_REPEATED_MESSAGES` in `test/lint.rb`: E32 (`file_command_handler.rb`, `save_file.rb`), E33 (`vim_pattern.rb`, `substitute_lines.rb`), E474 (`history_command_handler.rb`, `messages_command_handler.rb`), E477 (the delete, global, and substitute command handlers), E484 (`path_info.rb`, `visit_target.rb`, `open_file.rb`), E486 (`find_match.rb`, `substitute_lines.rb`), E488 (`register_count.rb`, `substitute_args.rb`, and the buffer, LspRestart, and LspStart command handlers), E939 (`register_count.rb`, `substitute_lines.rb`). Recorded by `implement-contracts-c`, queued in `messages-tidy`. Why it matters: a wording fix can reach one copy and miss the others; lint refuses a new repeat but keeps these listed. Fix outline: one `Domain::Messages` constant or function per message, called from every file, and the line removed from `KNOWN_REPEATED_MESSAGES` (lint fails on a listed message that no longer repeats).
- Also: test/lint.rb
- Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open, `KNOWN_REPEATED_MESSAGES` in test/lint.rb lists seven messages that still repeat (E32 in 2 files, E33 in 2, E474 in 3, E484 in 3, E486 in 3, E488 in 6, E939 in 2), and E477 has its home in `Domain::Messages` already, so the list lost its line; moved here from the architecture backlog because `Domain::Messages` is the file the fix grows, and left open because the one fix is a change of eighteen files and test/lint.rb that needs a compiled run of test/lint.rb and of the tests of those files, which the toolchain this delivery lacks cannot give.
- Category: design
- Added: 2026-11-07
