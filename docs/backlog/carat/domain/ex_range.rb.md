# Backlog: carat/domain/ex_range.rb

## spinel-rebump quality advisory at carat/domain/ex_range.rb:46

Tests beside every behavior change: the new `Utf8.boundary` calls in `ExRange` and `MarkdownText` (`carat/domain/markdown_text.rb:53` and `:277`) have no test row, so dropping one brings the `IndexError` back unseen on text that is not UTF-8. Fix outline: add a row each, an ex range with a 0x80 after a comma and a markdown body with a 0x80 after a newline and after a `](`.
- Also: carat/domain/markdown_text.rb
- Category: editor
- Added: 2026-11-14

### A range alone past the last line gives E16
- Location: carat/domain/ex_range.rb:51
- Why: :99 on five lines is refused, but Neovim and docs/compatibility.md move to the last line, E16 only before a command. Folded into core-correctness-b.
- Fix: clamp the last address in ExecuteEx#go_to, with a row in test/editor_cmdline.rb.
- Also: docs/compatibility.md, test/editor_cmdline.rb
- Category: editor
- Added: 2026-11-17

### ExRange resolve answers E16 for an implicit offset Neovim reads (vim-line-commands-b quality)
- Location: carat/domain/ex_range.rb:151
- Why: resolve now answers E16 for a range piece Neovim reads as an implicit offset (`.5`, `$ 1`, `. 5`), where it answered Not implemented before, since unread? counts only + - ; / ? ' and bare digit runs; a behavior change without its test.
- Fix: treat an address base (. or $) followed by digits or blanks as unread too, and add a domain_ex_range row for `.5d`.
- Category: editor
- Added: 2026-11-18
