# Proposal: Glass warm look one, the gutter, the status bar, and the chrome

## Why

The user's decisions of 2026-12-05 on the Glass warm council and the design refinement council plan Glass warm round 2 as five sprints on track B; this is the second, delivered from docs/sprints/sprint.20261205T113101Z.md after the palette merged. The refinement council measured the screens at 80x24, 120x36, and 160x48 and found cells that sit on the wrong column: the gutter with one cell between the numbers and the code and no sign column in a split, tab labels and command-line text off the chrome edge, a status pill of five widths with a right group that moves with the position, a split that meets with a plain bar and a notch in the winbar strip, a diagnostic message cut in the last screen column, and a start-screen hint block one cell left of the gem. The user also asked, on 2026-12-05, for synchronized output on every frame.

## What Changes

- Task 8 (theme 1): every frame is one write that opens with CSI ? 2026 h and closes with CSI ? 2026 l, around the cursor hide and show; leave ends with CSI ? 2026 l; no mode query is ever sent; docs/architecture.md says so.
- Task 1 (theme 2): docs/design.md gains the grid as its binding layout rules, and its Alignment, Spacing, and element notes agree with it; a tools test reads it.
- Task 2 (theme 3): the gutter is sign 1, digits max(3, n), and 2, in every window, so code starts at x+6.
- Task 3 (theme 4): chrome text starts on col 1: tab labels, the command line, no visual-mode echo, and the reading view's active tab drawn as every active tab.
- Task 4 (theme 5): the status bar: a 9-cell pill, the file at col 11, a fixed 7-cell position field, transient segments growing leftward, pending keys ending at cols - 2, grouped counts, one drop order, 7 segments.
- Task 5 (theme 6): splits meet with a joint, the winbar strip is one surface, and a horizontal split draws no rule row.
- Task 6 (theme 7): a cut diagnostic message ends at cols - 2.
- Task 7 (theme 8): the start screen's hint block is centred on the gem and no cursor is drawn there.

## Impact

- carat/adapters: `ScreenPresenter`, `LinePainter`, `FramePresenter`, `TabBar`, `StatusBar`, `Winbar`.
- carat/domain: `Window`, `Layout`, `StatusSlots`, `StartScreen`, `StartArt`.
- docs: architecture.md (one line), design.md (the grid).
- tools: `glass_warm_grid_test.sh`, `glass_warm_review_test.sh` (the wording of the review findings).
- Delta specs: screen-rendering for task 8 now; each later theme adds the delta specs of the requirements it changes (screen-rendering, buffer-tabs, command-line-mode, status-bar, start-screen) in its first commit, beside the code it reads.

## Out of scope

- Painter hex values (the palette sprint); the float inset, placement, side panels, and lists (the next two look sprints); motion.
- The code bugs deferred in docs/sprints/deferred.md.
