# Design: the Glass warm palette

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb`, on a new test file named for it where an existing file serves another task of this sprint (`test/domain_theme.rb` is task 3.2's), a docs task runs `sh tools/glass_warm_docs_test.sh GROUP`. Existing rows a behavior change moves are updated in that task's fix commit or, for value pins, once in task 3.2, never loosened. A snapshot is the output of the test runner (`make test-one` writes it beside the build), reviewed.

## The report and the family (theme 1)

`Themes.find(name, background, reported)` takes the option's name, the option's background word, and the background the terminal reported: `TerminalBackground::DARK`, `LIGHT`, or `UNKNOWN` (the empty string). `carat-dark` and `carat-light` are one family: a `LIGHT` report picks the `carat-light` array, a `DARK` report the `carat-dark` array, and `UNKNOWN` (or any other word) the array the name gives, the default `carat-dark` for an unknown name. `one_dark`, `one_light`, `dark_plus`, and `light_plus` are drawn as named whatever the report. `carat-blue` is one name with two arrays, the dark one in `PALETTES` beside its name and the light one a constant the lookup reaches, picked by the same rule; its `Theme#name` is `carat-blue` for both. `option.background terminal` still leaves BG and FG to the terminal. A picked palette's `Theme#name` is the palette's own name, `carat-light` for a light report on `option.theme carat-dark`, and `:set theme?` and `:colorscheme` show the option's value, which the options hold unchanged.

`NAMES` grows by one name, `carat-blue`, after `carat-light`, and `PALETTES` stays aligned with it; the light variant, `CARAT_BLUE_LIGHT`, is not in the aligned table. Today's `CARAT_DARK` and `CARAT_LIGHT` keep their values under the new names `CARAT_BLUE_DARK` and `CARAT_BLUE_LIGHT`, and `CARAT_DARK` and `CARAT_LIGHT` stay the arrays of the names `carat-dark` and `carat-light` with today's values until task 3.2 replaces them: until then the lookup's "own palette" row skips the pair a copy of values makes.

The screen presenter reads `@terminal.background` itself each time `use_theme` is called (the call that already runs every frame, which never waits for the answer) and keeps the triple of name, background word, and report it built the table for: an answer that arrives after the first frame changes the triple once and repaints once, the same answer again changes nothing. `EditorAssembly` builds the first presenter from the same read. `FakeTerminal#answer_background` lets a test answer.

## The tests of theme 1

`test/domain_theme_background.rb` (1.1) reads the lookup by name, report, and background word. `test/editor_colorscheme.rb` (1.2) holds the editor row: the fake terminal answers "light" after the first frame, the next frame is drawn in full in `carat-light`, and a frame after the same answer is not. `test/domain_theme_blue.rb` (2.1) pins both of `carat-blue`'s arrays by value, runs the contrast rules of `test/domain_theme.rb` on the light variant (the loops there walk `NAMES`, which holds the dark one), and reads `option.theme carat-blue` in `.caratrc` (the check `:set theme` shares). The pins of `test/editor_cmdline_complete.rb` (the completion of the names) and the rows of `test/editor_colorscheme.rb` (each shipped name) gain `carat-blue` in 2.1's fix commit, since they pass or fail with the name list the fix changes. The value pins of `test/domain_theme.rb` that read today's blue (guides, borders, search, panels, the lsp and pill rows) point at `carat-blue` in 2.1's red commit, so task 3.2 changes `carat-dark` without touching them; `RECEDING` names `carat-blue` too.

## The shared groups (theme 3)

The rows of `Themes::GROUPS` change in the task that names them: `FloatTitle` is `FG` on `FLOAT`, bold (4.1); `PmenuMatch` is `MARK` on `FLOAT`, regular and bold at 16 colors (4.1); `MarkupRaw` is `RAW_FG` on `RAISE`, the float layer of its id taking `RAISE_FLOAT` for its ground, a three-line special case in `from_palette` after the float loop (4.1); `StatusLineModeNormal` is `PANEL_FG` on `PILL`, bold, which `O-PENDING` shares through `StatusBar.mode_group` (4.2); `@markup.raise` is `FG` on `BAND` and `@markup.raise.label` `FAINT` on `BAND` (4.4). Two UI groups, `StartSparkle` (`MARK`, no ground, 4.1 defines it and 4.3 draws the sparkle in it) and `Shadow` (`SHADOW_FG` on `SHADOW`, which look two draws), take the ids 75 and 76 after `SidebarBranch`, and the syntax groups start at 77: the counts pin of `test/domain_theme.rb` becomes `[77, 30, 13, 13]` (the sprint wrote the last count as 6; main holds thirteen markup groups). Every other id moves by two with the layers, and the snapshots that print an id are regenerated.

Rows past the buffer's end draw nothing: the presenter's `TILDE` row is blank like a sidebar's, so the `EndOfBuffer` group keeps its row, which no cell carries. It is a group Neovim knows by name and a plugin colour scheme may set, and nothing is lost by keeping it.

`Shadow` has no text: it is exempt from the contrast rule like the gem's seams, and at 16 colors it is the one group that shows as plain (the palette's `SHADOW` roles hold -1 there).

The reading view has one raise: `@markup.raise` draws both the code band and an inline code span, so the span takes the band's ground too, which reads at 4.5:1 for `FG` in every palette (`test/domain_theme_roles.rb` holds it). `@markup.raw` (a documentation float's code span) takes `RAW_FG` on `RAISE`. A row of the band has no cursor-line tint because `@markup.raise` and its label own a ground, which the cursor-line layer keeps as it does for any group with a background of its own; the tokens of a highlighted block keep their syntax groups, as before, and are not touched here. The band is not drawn at 16 colors or under `NO_COLOR`: the reading view already holds that (its 2-cell indent stays), and `BAND`'s 16-color index is -1.

The tilde rows' removal moves the rows of `test/adapters_frame_presenter.rb` that show `~` (its window rows, both windows' rows, the three `showtabline` rows, and the sidebar row) and the snapshots of the editor tests that print a screen: they change in 4.1's fix commit, with the groups' rows.

`light_plus` is the one palette whose `PILL` is not its selection: its bar is blue (#0068ad) under white text, which reads at 1.5:1 on the pale selection, so its pill fill is #004f85, a deeper blue than the bar (white on it 8.5:1, 7.0:1 at 256 colors), and `test/domain_theme_roles.rb`'s pin for it moves in 4.2's fix commit with the group row. The pill's pins in `test/domain_theme.rb` (the five pill rows of `one_dark`, the light pill) move in 4.2's fix commit, and the markup tone rows in 4.1's and 4.4's, once each.

## The tests of theme 3

`test/domain_theme_groups.rb` (4.1) pins the rows of `FloatTitle`, `PmenuMatch`, `MarkupRaw` (and its float layer), the two new groups' ids, names, and rows, and the blank rows past the end through the editor harness; `test/adapters_status_bar.rb` (4.2) gains the pill's rows in `carat-dark`, `carat-light`, and at 16 colors, and the quiet segments' groups; `test/editor_start_screen.rb` (4.3) holds the sparkle's group; `test/domain_reading_band_ground.rb` (4.4) pins the band's ground, its label, and the cursor-line layer in both carat palettes at 24 bits and 256 colors, and the absence of a ground at 16 colors.

## Later themes

Each later theme adds its delta requirements to the spec of this change before its first task, as it is applied, and records its design here.
