# Backlog: carat/domain/diagnostic.rb

## The diagnostics display leaves out navigation, the full text, and colors

- Where: `diagnostics-display` (`Buffer#set_diagnostics`, `FramePresenter#paint_diagnostic`). Left out of the change by its proposal.
- Why it matters: Neovim users expect `]d` and `[d` to move between diagnostics and a float with the full message of several lines; the signs are drawn in the one `SignColumn` group, not in `DiagnosticSignError` and its siblings, so an error and a hint differ only by glyph; signs keep the icon set in force when they were published until the next publish.
- Fix outline: two motions over the buffer's marks bound in the five modes; a float showing the message; a group per mark in `SignLayer`, compared in `PaintedRows`; signs redrawn when `icons` changes. Each with a table row.
- Rechecked: at the backlog-sweep delivery: a group per sign is done (each sign takes the group of its icon, DiagnosticError and its siblings, docs/compatibility.md), while `]d` and `[d` and the float with the full message stand; moved here from the general backlog, since the marks and the signs are this file's diagnostics.
- Category: ide
- Added: 2026-11-07
