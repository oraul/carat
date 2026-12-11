# Proposal: the finder as wide as the screen

## Why

The user said of the finder on a laptop terminal at full screen (120 to 200 columns): "About the sizing of float for find files and preview became so small and not readable anymore", and asked "I want the ctrl d and u to page up and page down the list please". Today the float is centred under a 140-column cap, so at 160 and 200 columns it leaves 20 and 60 columns empty, the list takes a third of the frame so most paths of a real project are cut from the left, and 14 of 40 preview rows end in `…`. The user decided on 2026-12-09, on the containers panel council, finder option 3 ("Going with your recommendation"): a float as wide as the screen, a list as wide as the widest path, preview lines that wrap with a faint `↪`, and `<C-d>` and `<C-u>` that move the highlight half a page. The sprint file is `docs/sprints/sprint.20261209T091142Z.md`, the third of three that run after the Spinel bump; it reverses the honest cut of the preview (`docs/sprints/sprint.20261207T185512Z.md`, task 1), which these words replace.

## What Changes

- The finder and grep float spans the screen (w = cols - 2, left = 1, today's rows), and the list is as wide as the widest path of its listing, read once when the picker opens: wL = clamp(P + 2, 36, min(I - 82, I/2)), I = cols - 10, so typing never moves the joint and the preview keeps at least 80 text cells where the screen has them (task 1).
- The host's float painter gains a wrap option: `FloatOptions` gains a `wrap` field (false by default, so every caller keeps today's paint), a float opened with it wraps a line longer than its text room on further rows, each starting with a faint `↪` in the mark column, after a hang of min(indent, 24, room/2), breaking after the last space or one of `, ( .` within its last 16 cells. The finder's and grep's preview floats open with it, so no preview row ends in `…`, and a later log float can reuse it. The plugin API's minor goes up by one from main's (task 2).
- `<C-d>` and `<C-u>` move the finder's highlight half a page, floor(list rows / 2), in the files, grep, buffer, and recent lists, the list keeping its own top so the highlight keeps its screen row as in Vim, the preview following with one read per key; they are bound only in the finder's prompt, so `:` and the palette keep `<C-u>` as `cmdline.delete_line`, and `^d ^u page` joins the keys in the bottom border (task 3).

## Capabilities

### Modified Capabilities

- `file-finder`: the box, the joint and the list width (task 1), the preview wrap in place of the cut (task 2), the paging keys and the border (task 3).
- `plugin-host`: the `wrap` float option and the API minor (task 2).

## Out of scope

- A name-first or stacked finder list (recorded in `docs/queue-feature.md`'s Pool); the stacked preview under 100 columns stays in `docs/sprints/deferred.md`, candidate D.
- The logs float and the log views' keys (the log sprints); this change names the logs float only in the text of `docs/design.md` the sprint file gives.
- The finder's backlog (sweep eight, task 1, runs after this sprint).

## Docs left unchanged

- CLAUDE.md, `docs/conventions.md`, `docs/workflow.md`: no hard rule, make target, or workflow step changes.
- docs/compatibility.md: unchanged, no Neovim command is added or changed; the finder is a plugin of the editor's own.
- docs/architecture.md: unchanged, no layer, module, or rule changes; the float painter and `FloatOptions` gain an option in later themes inside their layers.

## Impact

- `carat/plugins/finder/plugin.rb`, `carat/plugins/finder/grep.rb`, `carat/plugin_api.rb`, `carat/domain/float_window.rb`, `carat/adapters/float_painter.rb`, `carat/use_cases/plugins/window_requests.rb`, `config/default.caratrc` (no change expected; the keys are the plugin's own).
- Tests: a new `test/editor_finder_wide.rb`, `test/editor_finder_preview_wrap.rb`, `test/editor_finder_page.rb`; the rows of the finder box tests restated.
- Docs: `docs/design.md` (sections 4, 8, and 9), `docs/plugins.md`, `docs/actions.md`, `docs/codebase-map.md`, and the delta specs of `file-finder` and `plugin-host`.
