# Backlog: carat/adapters/frame_presenter.rb

## Small surface and wording tidy of the sweep (sprint-14 sweep quality)

- Where: `display_col` in `carat/adapters/frame_presenter.rb` line 359, public with one internal caller, `display_width` at line 365; one part of the sprint-14 sweep's quality entry, whose other parts are in the backlogs of the process runner, the window requests, and the file requests.
- Why it matters: needless public surface: nothing outside the presenter calls `display_col`, so its public place reads as an interface the presenter does not offer.
- Fix outline: move `display_col` below `private`, or call `Domain::DisplayWidth.column` from `display_width` and drop the wrapper. Queued in `ui-code-tidy`.
- Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open, `display_col` is public (above the `private` of line 401) and `display_width` is its only caller; the entry moved here from the keymap backlog, where only its `apply` part (made private by the keymap sweep) was the keymap's.
- Category: editor
- Added: 2026-11-17
