# Backlog: carat/domain/json.rb

## Json.pretty_generate has no production caller

- Where: `carat/domain/json.rb` line 36 at c1b3a12, called only by `test/json.rb` (periodic quality). Queued in item 46, dead methods.
- Why it matters: dead code the map lists as part of the JSON-RPC library.
- Fix outline: remove it and its test row, or record why the library keeps it.
- Also: test/json.rb
- Category: editor
- Added: 2026-11-09

### Json repeats the plain byte predicate (sprint-16 sweep quality)

- Location: carat/domain/json.rb:469 (Writer#plain?, Parser#ascii_text?, write_string inline).
- Why: one predicate in three spellings.
- Fix outline: one module-level Json.plain_byte? used by all.
- Category: editor
- Added: 2026-11-18
