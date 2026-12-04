# Backlog: carat/domain/docs_text.rb

## Documentation formatting scans every token quad per row

- Where: `tokens_of` in `carat/domain/docs_text.rb` line 111 (per row, from styles) and `copy_spans` at line 83 (per wrapped piece), at the `quick-docs-styles` change. Quality advisory in `quick-docs-styles`.
- Why it matters: formatting costs rows times spans, up to 100 rows times thousands of token quads, on every completion selection change.
- Fix outline: walk the quads once with a cursor, since `wrap` appends them in row order, or keep a per-row start index.
- Category: editor
- Added: 2026-11-09
