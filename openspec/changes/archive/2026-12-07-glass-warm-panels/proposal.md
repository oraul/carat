# Proposal: Glass warm look three, the side panels and the lists

## Why

The user's decisions of 2026-12-05 on the Glass warm council and the design refinement council plan Glass warm round 2 as five sprints on track B; this is the fourth, delivered from docs/sprints/sprint.20261205T113103Z.md after look two merged. The refinement council measured the side panels and the lists at 80x24, 120x36, and 160x48: an explorer fixed at 30 cells and a git panel at 40 whatever the screen, a selected row whose fill stops one cell short of the panel's edge, an empty-folder sentence that reads as a selected row, git letters in two columns on the last screen column, a bar on the row the explorer's cursor is not on, a palette whose id column takes the room of its descriptions and whose keys are left-aligned in a 9-cell notation, grep rows with ragged code columns, and labels cut in two shapes. Look one wrote the grid into docs/design.md (section 9); this sprint moves the panels and lists onto it, painter constants and placement rules only, with no hex.

## What Changes

- Task 1, theme 1: one width rule for the side panels, clamp(cols - 87, 24, 36) cells plus the edge. A new host request, `side_width` (plugin API 2.23), answers the width a sidebar opens at, so the explorer and the git status panel read the rule instead of their fixed 30 and 40; an explicit `plugin.explorer.width`, `plugin.git.width`, or `option.layout.left_width` still wins. The shipped default of `plugin.explorer.width` becomes 0, which means the rule.
- Task 2, theme 2: row fills cover the whole panel row, the sidebar's edge cell included, and an empty-state row takes none.
- Task 3, theme 3: the git panel has one left edge, one letter column at cols - 2 in colour, the row anatomy of a list (bar, fill, bold label), and `Staged` and `Changes` groups in sentence case.
- Task 4, theme 4: the explorer marks one row, the cursor's, with the bar, the fill, and the bold label; the current file keeps a bright name.
- Task 5, theme 5: the palette drops its id column, writes its keys in carat notation right-aligned two cells after the description, shows the selected command's id dim in the bottom border, and builds the keys once when it opens.
- Task 6, theme 6: grep rows draw as columns: path, line number, code.
- Task 7, theme 7: one cut shape, trailing spaces trimmed before the dim `…`, in the palette, finder, explorer, git panel, and winbar.

## Impact

- carat/domain: `Layout` (the width rule), `Highlight` and the panel rows' groups only when a task needs a group already in the palette.
- carat/use_cases: `PluginLink`, `WindowRequests` (side_width), `FollowPalette`.
- carat/adapters: `FramePresenter`, `FloatPainter`, `Winbar`.
- carat/plugins: explorer, git, finder.
- carat/plugin_api.rb: API 2.23, one request added; docs/plugins.md.
- config/default.caratrc and carat/domain/default_config.rb (generated): `plugin.explorer.width 0`.
- docs: design.md (section 8 already reads 36 at most), compatibility.md, examples.md, codebase-map.md.
- Delta specs: each theme adds the delta specs of the requirements it changes in its first commit, beside the code it reads (file-explorer, git-panel, plugin-host now).
- docs/architecture.md: unchanged, no layer, port, or rule of the architecture changes; the plugin API gains one request and its minor version.

## Out of scope

- Painter hex values (the palette sprint); the gutter, status bar, and chrome (look one); the floats (look two); motion.
- The code bugs deferred in docs/sprints/deferred.md: the diff as a split (L16's other part), the code window of at least 46 cells (N3).
