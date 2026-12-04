# Backlog: carat/use_cases/docs/format_docs.rb

## Fenced code paths in the documentation formatter have no test

- Where: `carat/use_cases/docs/format_docs.rb` line 40, at the `quick-docs-styles` change: the path where the tokenizer raises (block left plain, plugin disabled), and the tokenizer state carried across a block's rows and reset per block. Quality advisory in `quick-docs-styles`.
- Why it matters: a regression in either path would show wrong colors or keep a failing plugin enabled, unnoticed.
- Fix outline: add `test/adapters_hover.rb` rows with a raising tokenizer double, and with a fenced Ruby string spanning two lines followed by a second block.
- Also: test/adapters_hover.rb
- Category: editor
- Added: 2026-11-09
