# Proposal: the Glass warm palette

## Why

The user decided on 2026-12-05, on two design councils (the Glass warm council and the design refinement council), that carat's default look is Glass warm: a warm dark and a warm light palette as the new `carat-dark` and `carat-light`, today's blue palettes kept as `carat-blue`, selectable in `.caratrc`, and every look decision judged for a backend developer who reads documentation, logs, diffs, and long code in a terminal all day. This is the first of the five sprints of Glass warm round 2 on track B, delivered from docs/sprints/sprint.20261205T113100Z.md: the palette. The look, gutter, float, panel, and motion sprints follow it, each its own delivery.

## What Changes

- Tasks 1 and 2 (theme 1): `Themes.find` takes the background the terminal reports beside the two option values, so `carat-dark` and `carat-light` are one family picked by the report (no report keeps the palette the option names), and the editor repaints once when the answer arrives after the first frame; `carat-blue` is a theme of its own holding today's two arrays unchanged, known in `.caratrc`, on `:set theme`, and on `:colorscheme`, its variant picked by the same rule; the mechanism tests that pin today's blue values point at it.
- Task 3 (theme 2): every palette holds the seven new roles `RAISE`, `RAISE_FLOAT`, `SHADOW`, `SHADOW_FG`, `RAW_FG`, `BAND`, and `PILL` (57 roles), and `carat-dark` and `carat-light` take the Glass warm values, the pins rewritten once.
- Task 4 (theme 3): the shared groups take the Glass warm rows: titles in text weight, matched letters in the accent, the code span on the raise, no `~` past the end, the start sparkle and the shadow as groups of their own, a quiet NORMAL pill, and the reading view's code band on `BAND`.
- Task 5 (theme 4): seven unicode icon changes, the nerd kinds' own glyphs, quiet icon colours, and the changed sign's own shape.
- Tasks 6 to 8 (theme 5): the git diff draws added and removed lines in their own groups with the prefix held; the language server state reads by name and glyph; no cursor line and no indent guides inside a visual selection.
- Tasks 9 and 10 (theme 6): `option.indentguides scope`, and docs/design.md renamed to Glass warm and opening with who carat is for.

## Impact

- carat/domain: `Themes`, `Highlight`, `Icons`, `Options`, `StartArt`; carat/adapters: `ScreenPresenter`, `EditorAssembly`, `StatusBar`, `FramePresenter`, `IndentGuides`, `LinePainter`; carat/doubles: `FakeTerminal`; carat/plugins/git; carat/use_cases: `CompleteCommandLine`.
- openspec/specs: `color-themes` (theme 1 adds its delta here; each later theme adds its own before its first task).
- docs/compatibility.md: changed, the `option.theme` row and its paragraph name `carat-blue` and the report.
- docs/architecture.md: unchanged, no layer, use case, or port is added: a palette array, a lookup rule in the domain's `Themes`, and a read of the terminal port's existing `background` by the screen presenter.
- README.md: unchanged, it names no palette.
- Every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget).

## Out of scope

The reader of the terminal's answer (an unanswered query, a late reply, an introducer split between reads) is the features sprint's `background-theme`; this change reads only the value `AnsiTerminal#background` already returns. The look, gutter, float inset, side panel, and motion sprints, the reading view's headings (reading-nav), a user theme file, and the frameless tables in floats (sprint task 11), which wait on reading-nav's fit and are deferred.
