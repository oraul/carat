# Backlog: carat/domain/diagnostic.rb

## The diagnostic severities are mapped in five files

- Where: `carat/domain/diagnostic.rb` (line 8 at fb09c6b) holds the LSP severity numbers 1 to 4, while their meaning is spread over the icon names in `JsonRpcLanguageGateway#apply` (`carat/adapters/json_rpc_language_gateway.rb` line 443), `glyphs[severity - 1]` in `Buffer#set_diagnostics` (`carat/domain/buffer.rb` line 304), `FramePresenter.diagnostic_group` (`carat/adapters/frame_presenter.rb` line 956), the four `paint_count` calls and the group chain of `StatusBar` (`carat/adapters/status_bar.rb` lines 228 to 231 and 281 to 284), and the counts index of `StatusSlots#count_diagnostics`. Periodic quality at fb09c6b.
- Why it matters: a fifth severity or a reordered icon set must be changed in each of the five places, and nothing fails when one is missed.
- Fix outline: named severity constants on `Diagnostic` and one domain table of icon name and highlight group by severity, read by the gateway, the buffer, the presenter, and the bar. Queued in `diagnostics-tidy`.
- Also: carat/adapters/json_rpc_language_gateway.rb, carat/domain/buffer.rb, carat/adapters/frame_presenter.rb, carat/adapters/status_bar.rb
- Category: ide
- Added: 2026-11-07

## The diagnostics display leaves out navigation, the full text, and colors

- Where: `diagnostics-display` (`Buffer#set_diagnostics`, `FramePresenter#paint_diagnostic`). Left out of the change by its proposal.
- Why it matters: Neovim users expect `]d` and `[d` to move between diagnostics and a float with the full message of several lines; the signs are drawn in the one `SignColumn` group, not in `DiagnosticSignError` and its siblings, so an error and a hint differ only by glyph; signs keep the icon set in force when they were published until the next publish.
- Fix outline: two motions over the buffer's marks bound in the five modes; a float showing the message; a group per mark in `SignLayer`, compared in `PaintedRows`; signs redrawn when `icons` changes. Each with a table row.
- Rechecked: at the backlog-sweep delivery: a group per sign is done (each sign takes the group of its icon, DiagnosticError and its siblings, docs/compatibility.md), while `]d` and `[d` and the float with the full message stand; moved here from the general backlog, since the marks and the signs are this file's diagnostics.
- Category: ide
- Added: 2026-11-07
