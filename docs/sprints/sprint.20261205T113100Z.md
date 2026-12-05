# Sprint 20261205T113100Z

Decisions: the user's decisions of 2026-12-05 on two design councils (the Glass warm council and the design refinement council), recorded in the Decisions of docs/queue-feature.md: (1) the palette is Glass warm A with every fix of the Glass warm council, plus the refinement council's comfort and colour-blindness values, as the new default carat-dark and carat-light, today's blue palette staying as carat-blue, selectable in caratrc (the user: "Go with your recommendation"); (2) dark text one step down to #ded6ca (256 index 188), with tab names, raw text, and the status bar text at the same value, a quiet NORMAL pill (fill #3d322b dark, #dec5b1 light) instead of teal, and headings H1 to H3 bold in the reading view, set apart by space, overturning the reading council's bold-free headings (the user: "approve the first 3 please"); (3) reading-view tables are adaptive-ruler with the fit fixes (the user: "Go with your recommendation"); (4) motion is the refinement council's list except scrolling: no eased page or half-page glide in the reading view, scrolling stays instant everywhere, and kept are the notice exit (150 ms ease-out, its 33 ms arrival), the gem reveal (440 ms ease-out), the change flash (300 ms), the spinner (4 fps, dim), and option.motion on, reduced, or off, forced off under NO_COLOR and at 16 colours (the user: "About the scrolling, I don't know... it seems buggy sometimes, this is the only exception that I don't want (at least for now)"); (5) the style is renamed from Facet to Glass warm in docs/design.md, title and every reference; (6) who carat is for first, recorded in docs/design.md's opening: a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs, and long code, every look decision judged by that day (the user: "I'm a developer that focus everything in backend and now I'm a lot of time using Claude code terminal and reading a lot of documentation. So I stay a long time seeing the terminal."); the user's decisions win over both councils where they differ; Glass warm round 2 is five sprint files on track B, delivered in this order, each its own delivery: the palette (docs/sprints/sprint.20261205T113100Z.md), look one, the gutter, status bar, and chrome (docs/sprints/sprint.20261205T113101Z.md), look two, the float inset and placement (docs/sprints/sprint.20261205T113102Z.md), look three, the side panels and lists (docs/sprints/sprint.20261205T113103Z.md), and the motion sprint (docs/sprints/sprint.20261205T113104Z.md, after reading-nav merged), then features (docs/sprints/sprint.20261203T220601Z.md); track D stays reading-look (docs/sprints/sprint.20261204T152748Z.md, in delivery, untouched), reading-nav (docs/sprints/sprint.20261204T152749Z.md, which gains the table rhythm, the reading blocks, the row ruler, and the third-row landing as follow-up tasks), and mermaid-diagrams; the code bugs outside the look round (L11, L15, L16 as a split, N3, N8, N9) are in docs/sprints/deferred.md; every value, rule, drawing, and number a task needs is copied into these files, which name no council report, and an entry's quoted ids (L1 to L44, N1 to N10, R1 to R10, F1 to F10, M1 to M10) are the councils' own; the Where lines cite main at planning (ca6d2e7), and each sprint triages them against main as it then stands when it starts; every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget), as the queue's header asks; this sprint is (a), the palette, first of Glass warm round 2 on track B: R1 background detection first as its own small task (task 1), carat-blue added (task 2), every value of the final palette dark and light with its 256 and 16 mappings and the seven new roles RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, BAND, and PILL in all eight palettes, the value pins of test/domain_theme.rb and the other tests rewritten once, test first (task 3), the shared GROUPS rows and the colour changes of the painters (task 4), the icon set changes with the colour-blindness second cue F6 (task 5), the git diff groups and F7 (task 6), the language server state with F5 (task 7), F10 (task 8), indent guides for the cursor's block (task 9, low priority, offered as a default by the councils), docs/design.md with the Facet to Glass warm rename and who carat is for (task 10), and floats' frameless tables (task 11, low priority, R8); the Glass warm council's old items are placed by what they change: the colour, glyph, and doc items here (lsp_starting_state in task 7, distinct_256_tints in task 3, start_sparkle_is_ai_mark in tasks 4 and 5, glyph_double_meanings and explorer_type_mark_drift in task 5, deleted_file_missing_in_tree and replace_mode_missing in task 10, the roles of shadow_rule and the values of light_float_fill in task 3), and every old item or noise fix that is the same change as an alignment entry rides with that entry in its look sprint (steady_status_bar_widths with L5 in look one, hover_over_status_bar, notification_widths, notification_cut_without_ellipsis, keyhints_one_column, signs_beside_modal_float_not_dimmed, the depth step of shadow_rule and the completion frame of light_float_fill in look two, one_selected_explorer_row in look three), git_diff_title_control_char and search_count_missing going to docs/sprints/deferred.md as N8 and N9, and task_count_cell, focused_float, and pill_lightness dropped as the council said; the refinement council's popup tables (R8) wait on reading-nav's task 7 (the fit), so task 11 starts only once reading-nav merged and is deferred by the delivery otherwise; the reading view's heading split of the Glass warm council (MARKUP_HEADING_2 and _3, a BLUE h1) is not planned anywhere, since the user approved bold FG headings, which reading-nav's task 8 delivers; the spinner's recolour and the notice fades belong to the motion sprint; the one check on a real Mac stays with this sprint as a note for the user, not a task: the glyphs ✖ ╏ ✧ ↦ ≡ ◦ ○ ✓ ¹ ↪ ⋯ in Terminal.app (SF Mono falls back to Menlo), each one cell in carat's DisplayWidth and in DejaVu Sans Mono, nothing to install; the explorer width and current-row rules of look three supersede the features sprint's task 1 where they differ (its 36 columns become the clamp's upper bound, its current row follows one_selected_explorer_row), which the features delivery triages when it starts; no backlog entry or queue line moves for this sprint, and the backlog files held for round 2 in docs/queue-backlog.md stay held until its last sprint merges; change name for delivery: glass-warm-palette, branch feature/glass-warm-palette.

## Task 1: The theme follows the background the terminal reports (R1)

- Source: the user's decisions of 2026-12-05, Glass warm round 2's palette sprint, "R1 background detection first as its own small task"; docs/design.md section 2, R1 (no backlog entry or queue line holds it)
- Heading: `background-pick`
- Where: carat/domain/themes.rb:591 (find(name, background): the name alone picks the palette, the reported background never read), :25 (DEFAULT), :26 (NAMES); carat/drivers/ansi_terminal.rb:63 (background: "dark" or "light" once the terminal answered, "" before or without an answer); carat/ports/terminal_port.rb:44; carat/doubles/fake_terminal.rb:54 (UNKNOWN); carat/adapters/editor_assembly.rb:605 (the presenter built with Themes.find(theme, background)) and :668 (use_theme each frame); config/default.caratrc:74 (`option.theme carat-dark`); test/domain_theme.rb, test/editor_colorscheme.rb
- Accepted when: rows that fail before the fix, written first: Themes.find takes the reported background beside the two option values; with `option.theme carat-dark` or `carat-light` (one family, the planner's reading of R1, recorded in the delivery's spec) a "light" report gives carat-light, a "dark" report carat-dark, and no report ("") the theme the option names, carat-dark by default; one_dark, one_light, dark_plus, and light_plus stay as named whatever the report; `option.background terminal` still leaves BG and FG to the terminal; an editor row with the fake terminal answering "light" after the first frame repaints once in carat-light's background and does not repaint again for the same answer; `:set theme?` shows the name the user set, not the picked variant; `make test-one T=test/domain_theme.rb` and `make test-one T=test/editor_colorscheme.rb` pass
- Entry: the Glass warm council's code-and-process line, whole: "Wire R1 first as its own small change: Themes.find takes the background the terminal reports (OSC 11), so carat-dark or carat-light is picked (and carat-blue's dark or light variant), with one repaint when the answer arrives after the first frame. Until it ships, design.md section 7 lists R1 as drift." docs/design.md section 2: "R1, background. carat paints its theme background and picks `carat-dark` or `carat-light` from the background the terminal reports (OSC 11); `carat-dark` when it reports none." The reader of the answer (an unanswered query, a late reply's tail, an introducer split between reads) is the features sprint's task 2 (`background-theme`, docs/sprints/sprint.20261203T220601Z.md); this task reads only the value AnsiTerminal#background already returns. carat-blue's variant follows the same rule once task 2 adds it.

## Task 2: carat-blue keeps today's palettes as a theme of its own

- Source: the user's decisions of 2026-12-05: "today's blue palette stays as carat-blue, selectable in caratrc" (no backlog entry or queue line holds it)
- Heading: `carat-blue`
- Where: carat/domain/themes.rb:241 (CARAT_DARK), :296 (CARAT_LIGHT), :26 (NAMES), :572 (PALETTES), :577 (known?), :591 (find); config/default.caratrc:74 and the comment above it that names the themes; carat/domain/options.rb:317 (the theme word checked by Themes.known?); test/domain_theme.rb (the mechanism tests that pin carat-dark's values)
- Accepted when: rows that fail before the fix, written first: `option.theme carat-blue` is a known theme in caratrc and on `:set theme`; carat-blue is one name whose two arrays are today's CARAT_DARK and CARAT_LIGHT, every value unchanged (renamed, for instance CARAT_BLUE_DARK and CARAT_BLUE_LIGHT), its variant picked by task 1's rule (a "light" report gives today's CARAT_LIGHT, a "dark" report or none today's CARAT_DARK); NAMES grows by one name; the mechanism tests that today pin carat-dark's blue values (the layers, the 16-colour pairs, the 256 pins such as the panels at 233) point at carat-blue, so task 3 can change carat-dark without touching them; `make test-one T=test/domain_theme.rb` passes
- Entry: the Glass warm council: "carat-blue: today's CARAT_DARK and CARAT_LIGHT unchanged, as one name (carat-blue) whose variant follows R1; NAMES and PALETTES grow by one name and one array." and "Repoint the mechanism tests at carat-blue and pin the warm values anew." The user's decision: "today's blue palette stays as carat-blue, selectable in caratrc."

## Task 3: carat-dark and carat-light take the Glass warm values, seven new roles in every palette, the pins rewritten once

- Source: the user's decisions of 2026-12-05 (Glass warm A with every fix of the Glass warm council, the refinement council's comfort values, section 7, and colour-blindness values, section 8, and the user's #ded6ca and quiet pill on top) (no backlog entry or queue line holds it)
- Heading: `glass-warm-values`
- Where: carat/domain/themes.rb:101 (ROLES = 50), :241 and :296 (the carat arrays), :351 (ONE_DARK), :406 (ONE_LIGHT), :461 (DARK_PLUS), :517 (LIGHT_PLUS), :617 (the role tables sized by ROLES); test/domain_theme.rb (the 13 value pins, :340, :406 and :416 the pill pins, :480 "the bar is the carat themes' sapphire"); test/editor_screen.rb:26; test/editor_colorscheme.rb:95; test/adapters_screen_presenter.rb:193, :336, :353, :380; carat/adapters/sgr_table.rb (index_256, the nearest index for -1)
- Accepted when: test/domain_theme.rb rows written first, failing before the fix: every carat-dark and carat-light row equals the tables below (24-bit value, the 256 index drawn, the 16 index); ROLES is 57 (50, plus RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, BAND, PILL) and every one of the eight palettes (carat-dark, carat-light, carat-blue's two, one_dark, one_light, dark_plus, light_plus) holds all 57, so no role leaves a hole in a painted background; the other palettes' new roles equal the list below; the contrast rules (low_contrast, float_low_contrast, selected_low_contrast, the cursor-line layer) report nothing for any palette, and the pairs pinned below hold at 24-bit and at 256; the rule "the bar is the carat themes' sapphire" becomes "MARK is the carat themes' accent": the selected row's bar, the matched letters, and INC_SEARCH share MARK in carat-dark and carat-light, while carat-blue keeps BLUE equal to MARK; the about 20 value asserts of test/editor_screen.rb:26, test/editor_colorscheme.rb:95, and test/adapters_screen_presenter.rb:193, :336, :353, :380 are rewritten to the warm values in this task, once; `make test-one T=test/domain_theme.rb`, `make test-one T=test/editor_screen.rb`, `make test-one T=test/editor_colorscheme.rb`, and `make test-one T=test/adapters_screen_presenter.rb` pass
- Entry: the final palette, the Glass warm council's drop-in rows with the refinement council's comfort fixes (dark FG, TAB_NAME, RAW_FG, and PANEL_FG to #ded6ca, 256 nearest 188; instance variables drawn as text; numbers and symbols in the string hue; dark RAISE at 256 index 236; BAND; PILL) and colour-blindness fixes F1 to F4 (24-bit only, every 256 and 16 index kept) applied, as the user decided. Columns: role, 24-bit, the 256 value written in themes.rb (-1 for the nearest), the 256 index drawn (what Terminal.app shows), the 16 index (-1 for none), and why a row differs from the sketch. The light KEYWORD, CONTROL, and PREPROC rows write 95 where the colour-blindness row wrote -1, since that council says their 256 index stays 95 and -1 would give another index for #603a29.

  ### carat-dark

  | role | 24-bit | 256 in themes.rb | 256 drawn | 16 | why |
  |---|---|---|---|---|---|
  | BG | #1f1c19 | -1 | 234 | 0 |  |
  | FG | #ded6ca | -1 | 188 | 7 | comfort: one step down (the user) |
  | TAB_NAME | #ded6ca | -1 | 188 | 0 | comfort: = FG (the user) |
  | DIM | #a89f92 | -1 | 247 | 8 |  |
  | FAINT | #7a7166 | 243 | 243 | 8 |  |
  | GUIDE | #3b352f | -1 | 237 | 8 |  |
  | GUIDE_SCOPE | #5a5148 | 240 | 240 | 8 |  |
  | BORDER | #55493f | -1 | 239 | 8 |  |
  | ON_SEARCH | #e8e0d4 | 254 | 254 | 0 |  |
  | PANEL | #2e2925 | 237 | 237 | 7 |  |
  | PANEL_FG | #ded6ca | -1 | 188 | 0 | comfort: status bar text = FG (the user) |
  | PANEL_DIM | #b3a99b | -1 | 248 | 0 |  |
  | MARK | #d97757 | -1 | 173 | 3 | Glass warm: terminal colour 6: the accent takes the free basic slot 3 |
  | PANEL_NC | #181613 | 233 | 233 | 7 |  |
  | FLOAT | #2a2622 | -1 | 235 | 0 | Glass warm: terminal colour 1: nearest index 235 (COMMENT 246 and KEYWORD 138 pass only there); contrast's FAINT 244 not taken (feasibility merge) |
  | SELECTION | #3d322b | 238 | 238 | -1 |  |
  | CURSOR_LINE | #27231f | -1 | 235 | -1 |  |
  | SEARCH | #5e4829 | 58 | 58 | 11 | Glass warm: colour blindness 3: apart from the selection |
  | INC_SEARCH | #d97757 | -1 | 173 | 3 | Glass warm: terminal colour 6: red never fills at 16 colours |
  | ON_ACCENT | #1f1c19 | -1 | 234 | 0 |  |
  | ON_STRONG | #1f1c19 | -1 | 234 | 0 |  |
  | PANEL_YELLOW | #e2b86b | -1 | 179 | 0 |  |
  | PANEL_GREEN | #9ab874 | 107 | 107 | 0 | Glass warm: terminal colour 4: 107 sage, apart from YELLOW 179 |
  | PANEL_RED | #d07b8d | 210 | 210 | 1 | Glass warm: colour blindness 1 |
  | PANEL_BLUE | #8fbcb2 | -1 | 109 | 4 |  |
  | PANEL_CYAN | #8db4d6 | -1 | 110 | 0 |  |
  | RED | #c7798e | 204 | 204 | 9 | Glass warm: colour blindness 1: apart from clay and from green |
  | ORANGE | #e09b6b | 216 | 216 | 11 | Glass warm: terminal colour 5: 216 keeps the apricot apart from honey 179 |
  | YELLOW | #e2b86b | -1 | 179 | 11 |  |
  | GREEN | #9ab874 | 107 | 107 | 10 | Glass warm: terminal colour 4: 107 sage, apart from YELLOW 179 |
  | CYAN | #8db4d6 | -1 | 110 | 14 |  |
  | BLUE | #8fbcb2 | -1 | 109 | 12 |  |
  | PURPLE | #a57fae | 140 | 140 | 13 | colour blindness F3 |
  | DIFF_ADD | #283023 | 22 | 22 | 2 |  |
  | DIFF_CHANGE | #252c33 | -1 | 236 | 4 |  |
  | DIFF_DELETE | #3a2524 | 52 | 52 | 1 |  |
  | DIFF_TEXT | #33404d | 23 | 23 | 6 |  |
  | COMMENT | #988e83 | 246 | 246 | 8 | Glass warm: terminal colour 2: 246 apart from DIM 247 |
  | KEYWORD | #b38677 | 138 | 138 | 13 | colour blindness F1: one step quieter |
  | CONTROL | #b38677 | 138 | 138 | 13 | colour blindness F1 |
  | FUNCTION | #8fbcb2 | -1 | 109 | 12 |  |
  | TYPE | #e2b86b | -1 | 179 | 11 |  |
  | STRING | #9ab874 | 107 | 107 | 10 | Glass warm: terminal colour 4: 107 sage, apart from YELLOW 179 |
  | NUMBER | #9ab874 | 107 | 107 | 10 | comfort: numbers and symbols in the string hue |
  | CONSTANT | #9ab874 | 107 | 107 | 10 | comfort: numbers and symbols in the string hue |
  | OPERATOR | #b0a596 | 248 | 248 | 14 |  |
  | PREPROC | #b38677 | 138 | 138 | 13 | colour blindness F1 |
  | SPECIAL | #8fbcb2 | -1 | 109 | 12 |  |
  | IDENTIFIER | #ded6ca | -1 | 188 | 7 | comfort: instance variables drawn as text |
  | ESCAPE | #8db4d6 | -1 | 110 | 14 |  |
  | RAISE | #2f2b27 | 236 | 236 | -1 | comfort: code spans at 256 index 236, not 237 |
  | RAISE_FLOAT | #393530 | -1 | 236 | -1 | Glass warm: new: code span ground inside a float (RAISE would be 1.07:1 on FLOAT) |
  | SHADOW | #13110f | 232 | 232 | -1 | Glass warm: new: depth step under modal floats; off at 16 colours |
  | SHADOW_FG | #3a332d | 236 | 236 | -1 | Glass warm: new: glyph on the depth step |
  | RAW_FG | #ded6ca | -1 | 188 | 10 | comfort: = FG (the user) |
  | BAND | #2a2622 | 235 | 235 | -1 | new: code-block ground (R4) |
  | PILL | #3d322b | 238 | 238 | 4 | new: the quiet NORMAL pill fill (the user) |

  ```
          BG, 0x1f1c19, -1, 0,
          FG, 0xded6ca, -1, 7,
          TAB_NAME, 0xded6ca, -1, 0,
          DIM, 0xa89f92, -1, 8,
          FAINT, 0x7a7166, 243, 8,
          GUIDE, 0x3b352f, -1, 8,
          GUIDE_SCOPE, 0x5a5148, 240, 8,
          BORDER, 0x55493f, -1, 8,
          ON_SEARCH, 0xe8e0d4, 254, 0,
          PANEL, 0x2e2925, 237, 7,
          PANEL_FG, 0xded6ca, -1, 0,
          PANEL_DIM, 0xb3a99b, -1, 0,
          MARK, 0xd97757, -1, 3,
          PANEL_NC, 0x181613, 233, 7,
          FLOAT, 0x2a2622, -1, 0,
          SELECTION, 0x3d322b, 238, -1,
          CURSOR_LINE, 0x27231f, -1, -1,
          SEARCH, 0x5e4829, 58, 11,
          INC_SEARCH, 0xd97757, -1, 3,
          ON_ACCENT, 0x1f1c19, -1, 0,
          ON_STRONG, 0x1f1c19, -1, 0,
          PANEL_YELLOW, 0xe2b86b, -1, 0,
          PANEL_GREEN, 0x9ab874, 107, 0,
          PANEL_RED, 0xd07b8d, 210, 1,
          PANEL_BLUE, 0x8fbcb2, -1, 4,
          PANEL_CYAN, 0x8db4d6, -1, 0,
          RED, 0xc7798e, 204, 9,
          ORANGE, 0xe09b6b, 216, 11,
          YELLOW, 0xe2b86b, -1, 11,
          GREEN, 0x9ab874, 107, 10,
          CYAN, 0x8db4d6, -1, 14,
          BLUE, 0x8fbcb2, -1, 12,
          PURPLE, 0xa57fae, 140, 13,
          DIFF_ADD, 0x283023, 22, 2,
          DIFF_CHANGE, 0x252c33, -1, 4,
          DIFF_DELETE, 0x3a2524, 52, 1,
          DIFF_TEXT, 0x33404d, 23, 6,
          COMMENT, 0x988e83, 246, 8,
          KEYWORD, 0xb38677, 138, 13,
          CONTROL, 0xb38677, 138, 13,
          FUNCTION, 0x8fbcb2, -1, 12,
          TYPE, 0xe2b86b, -1, 11,
          STRING, 0x9ab874, 107, 10,
          NUMBER, 0x9ab874, 107, 10,
          CONSTANT, 0x9ab874, 107, 10,
          OPERATOR, 0xb0a596, 248, 14,
          PREPROC, 0xb38677, 138, 13,
          SPECIAL, 0x8fbcb2, -1, 12,
          IDENTIFIER, 0xded6ca, -1, 7,
          ESCAPE, 0x8db4d6, -1, 14,
          RAISE, 0x2f2b27, 236, -1,
          RAISE_FLOAT, 0x393530, -1, -1,
          SHADOW, 0x13110f, 232, -1,
          SHADOW_FG, 0x3a332d, 236, -1,
          RAW_FG, 0xded6ca, -1, 10,
          BAND, 0x2a2622, 235, -1,
          PILL, 0x3d322b, 238, 4,
  ```

  ### carat-light

  | role | 24-bit | 256 in themes.rb | 256 drawn | 16 | why |
  |---|---|---|---|---|---|
  | BG | #f8f4ee | 231 | 231 | 15 |  |
  | FG | #2e2925 | -1 | 235 | 0 |  |
  | TAB_NAME | #2e2925 | -1 | 235 | 0 |  |
  | DIM | #6b6157 | -1 | 241 | 8 |  |
  | FAINT | #8a8075 | -1 | 244 | 8 |  |
  | GUIDE | #e4ddd2 | -1 | 253 | 8 |  |
  | GUIDE_SCOPE | #c9bdad | 248 | 248 | 8 |  |
  | BORDER | #d2c6b6 | 250 | 250 | 8 |  |
  | ON_SEARCH | #2e2925 | -1 | 235 | 0 |  |
  | PANEL | #e8e1d6 | 253 | 253 | 7 |  |
  | PANEL_FG | #2e2925 | -1 | 235 | 0 |  |
  | PANEL_DIM | #5f564c | -1 | 240 | 0 |  |
  | MARK | #a94f2c | -1 | 130 | 4 |  |
  | PANEL_NC | #efe9df | 255 | 255 | 7 |  |
  | FLOAT | #fffdf9 | -1 | 231 | 7 |  |
  | SELECTION | #dec5b1 | 223 | 223 | -1 | Glass warm: contrast 3.1: 1.51:1 on BG, the test rule holds |
  | CURSOR_LINE | #f1ebe2 | -1 | 255 | -1 |  |
  | SEARCH | #f4dfa4 | 228 | 228 | 11 | Glass warm: colour blindness 5: index 228 |
  | INC_SEARCH | #a94f2c | 130 | 130 | 3 | Glass warm: contrast 3.2 (= MARK, BG text) and terminal colour 10 (index 3) |
  | ON_ACCENT | #f8f4ee | 231 | 231 | 0 | Glass warm: contrast 3.2: = BG |
  | ON_STRONG | #f8f4ee | 231 | 231 | 15 |  |
  | PANEL_YELLOW | #7a5a00 | 58 | 58 | 0 |  |
  | PANEL_GREEN | #3f5d01 | 22 | 22 | 0 |  |
  | PANEL_RED | #8a1444 | 125 | 125 | 1 | Glass warm: colour blindness 2 |
  | PANEL_BLUE | #276a5f | -1 | 23 | 4 |  |
  | PANEL_CYAN | #2b6690 | 25 | 25 | 0 | Glass warm: colour blindness 5: index 25 |
  | RED | #911649 | 125 | 125 | 1 | Glass warm: colour blindness 2: deeper crimson |
  | ORANGE | #9c5420 | 94 | 94 | 3 |  |
  | YELLOW | #7f5f00 | 58 | 58 | 3 |  |
  | GREEN | #436108 | 22 | 22 | 2 |  |
  | CYAN | #2d6a94 | 25 | 25 | 6 | Glass warm: colour blindness 5: index 25 |
  | BLUE | #2c7468 | 23 | 23 | 4 |  |
  | PURPLE | #662c6b | 96 | 96 | 5 | colour blindness F4 |
  | DIFF_ADD | #e5edd6 | 194 | 194 | 10 |  |
  | DIFF_CHANGE | #dde8ef | 189 | 189 | 14 | Glass warm: terminal colour 9: apart from DIFF_ADD 194 |
  | DIFF_DELETE | #f6dfdc | -1 | 224 | 9 |  |
  | DIFF_TEXT | #c8dbe8 | 153 | 153 | 12 |  |
  | COMMENT | #6f665c | -1 | 241 | 8 |  |
  | KEYWORD | #603a29 | 95 | 95 | 5 | colour blindness F2: deeper brown; 256 stays 95 |
  | CONTROL | #603a29 | 95 | 95 | 5 | colour blindness F2 |
  | FUNCTION | #2c7468 | 23 | 23 | 4 |  |
  | TYPE | #7f5f00 | 58 | 58 | 3 |  |
  | STRING | #436108 | 22 | 22 | 2 |  |
  | NUMBER | #436108 | 22 | 22 | 2 | comfort: numbers and symbols in the string hue |
  | CONSTANT | #436108 | 22 | 22 | 2 | comfort: numbers and symbols in the string hue |
  | OPERATOR | #5f564c | -1 | 240 | 6 |  |
  | PREPROC | #603a29 | 95 | 95 | 5 | colour blindness F2 |
  | SPECIAL | #2c7468 | 23 | 23 | 4 |  |
  | IDENTIFIER | #2e2925 | -1 | 235 | 0 | comfort: instance variables drawn as text |
  | ESCAPE | #2d6a94 | -1 | 24 | 6 |  |
  | RAISE | #eae3d8 | 254 | 254 | -1 | Glass warm: new: code span ground |
  | RAISE_FLOAT | #eae3d8 | 254 | 254 | -1 | Glass warm: new: code span ground inside a float |
  | SHADOW | #e4dcd1 | 253 | 253 | -1 | Glass warm: new: depth step under modal floats |
  | SHADOW_FG | #c9bdad | 250 | 250 | -1 | Glass warm: new: pinned to 250 (terminal colour) |
  | RAW_FG | #2e2925 | -1 | 235 | 2 | Glass warm: new: code span text, FG's colour with STRING's basic index |
  | BAND | #f2ede5 | 255 | 255 | -1 | new: code-block ground (R4) |
  | PILL | #dec5b1 | 223 | 223 | 4 | new: the quiet NORMAL pill fill (the user) |

  ```
          BG, 0xf8f4ee, 231, 15,
          FG, 0x2e2925, -1, 0,
          TAB_NAME, 0x2e2925, -1, 0,
          DIM, 0x6b6157, -1, 8,
          FAINT, 0x8a8075, -1, 8,
          GUIDE, 0xe4ddd2, -1, 8,
          GUIDE_SCOPE, 0xc9bdad, 248, 8,
          BORDER, 0xd2c6b6, 250, 8,
          ON_SEARCH, 0x2e2925, -1, 0,
          PANEL, 0xe8e1d6, 253, 7,
          PANEL_FG, 0x2e2925, -1, 0,
          PANEL_DIM, 0x5f564c, -1, 0,
          MARK, 0xa94f2c, -1, 4,
          PANEL_NC, 0xefe9df, 255, 7,
          FLOAT, 0xfffdf9, -1, 7,
          SELECTION, 0xdec5b1, 223, -1,
          CURSOR_LINE, 0xf1ebe2, -1, -1,
          SEARCH, 0xf4dfa4, 228, 11,
          INC_SEARCH, 0xa94f2c, 130, 3,
          ON_ACCENT, 0xf8f4ee, 231, 0,
          ON_STRONG, 0xf8f4ee, 231, 15,
          PANEL_YELLOW, 0x7a5a00, 58, 0,
          PANEL_GREEN, 0x3f5d01, 22, 0,
          PANEL_RED, 0x8a1444, 125, 1,
          PANEL_BLUE, 0x276a5f, -1, 4,
          PANEL_CYAN, 0x2b6690, 25, 0,
          RED, 0x911649, 125, 1,
          ORANGE, 0x9c5420, 94, 3,
          YELLOW, 0x7f5f00, 58, 3,
          GREEN, 0x436108, 22, 2,
          CYAN, 0x2d6a94, 25, 6,
          BLUE, 0x2c7468, 23, 4,
          PURPLE, 0x662c6b, 96, 5,
          DIFF_ADD, 0xe5edd6, 194, 10,
          DIFF_CHANGE, 0xdde8ef, 189, 14,
          DIFF_DELETE, 0xf6dfdc, -1, 9,
          DIFF_TEXT, 0xc8dbe8, 153, 12,
          COMMENT, 0x6f665c, -1, 8,
          KEYWORD, 0x603a29, 95, 5,
          CONTROL, 0x603a29, 95, 5,
          FUNCTION, 0x2c7468, 23, 4,
          TYPE, 0x7f5f00, 58, 3,
          STRING, 0x436108, 22, 2,
          NUMBER, 0x436108, 22, 2,
          CONSTANT, 0x436108, 22, 2,
          OPERATOR, 0x5f564c, -1, 6,
          PREPROC, 0x603a29, 95, 5,
          SPECIAL, 0x2c7468, 23, 4,
          IDENTIFIER, 0x2e2925, -1, 0,
          ESCAPE, 0x2d6a94, -1, 6,
          RAISE, 0xeae3d8, 254, -1,
          RAISE_FLOAT, 0xeae3d8, 254, -1,
          SHADOW, 0xe4dcd1, 253, -1,
          SHADOW_FG, 0xc9bdad, 250, -1,
          RAW_FG, 0x2e2925, -1, 2,
          BAND, 0xf2ede5, 255, -1,
          PILL, 0xdec5b1, 223, 4,
  ```

  The 16-colour note, whole: "Every role keeps today's 16-colour index except INC_SEARCH (both themes) and dark MARK, which move to 3: red never fills, and the accent takes the free slot. Light MARK stays 4." carat-dark RED stays on bright index 9 at 16 colours (GNOME's index 1 is 2.09:1 for a protanope on the dark ground); dark RED stays 204 at 256 (the 205 pin was declined: it drops error ✖ against info ◆ from 12.8 to 2.0 under deuteranopia). ON_SEARCH stays #e8e0d4 / 254 in dark (at #ded6ca text on SEARCH would be 4.67:1 at 256); ORANGE keeps #e09b6b / #9c5420 for what is left of it.

  The new roles in the other palettes, derived by the Glass warm council's rule (RAISE = BG 8% toward FG, RAISE_FLOAT = FLOAT 8% toward FG, SHADOW = BG 38% toward black in dark or 10% toward FG in light, SHADOW_FG = GUIDE in dark or BORDER in light, RAW_FG = FG with STRING's 16 index), each row role, 24-bit, 256 (-1 nearest), 16:
  - carat-blue dark (today's CARAT_DARK): `RAISE, 0x292b34, -1, -1` (FG on it 8.79:1); `RAISE_FLOAT, 0x23252d, -1, -1` (9.52:1); `SHADOW, 0x111218, -1, -1` (1.11:1 against BG); `SHADOW_FG, 0x30364b, -1, -1`; `RAW_FG, 0xc8ccd8, -1, 10`
  - carat-blue light (today's CARAT_LIGHT): `RAISE, 0xebebee, -1, -1` (10.58:1); `RAISE_FLOAT, 0xdddfe5, -1, -1` (9.45:1); `SHADOW, 0xe7e7ea, -1, -1` (1.19:1); `SHADOW_FG, 0xc9cdd9, -1, -1`; `RAW_FG, 0x2f3340, -1, 2`
  - one_dark: `RAISE, 0x32373f, -1, -1` (5.62:1); `RAISE_FLOAT, 0x2c3037, -1, -1` (6.22:1); `SHADOW, 0x191b20, -1, -1` (1.23:1); `SHADOW_FG, 0x737a8a, -1, -1`; `RAW_FG, 0xabb2bf, -1, 10`
  - one_light: `RAISE, 0xeaebeb, -1, -1` (9.49:1); `RAISE_FLOAT, 0xe1e1e3, -1, -1` (8.68:1); `SHADOW, 0xe7e7e8, -1, -1` (1.18:1); `SHADOW_FG, 0x84868e, -1, -1`; `RAW_FG, 0x383a42, -1, 2`
  - dark_plus: `RAISE, 0x2d2d2d, -1, -1` (9.29:1); `RAISE_FLOAT, 0x333334, -1, -1` (8.51:1); `SHADOW, 0x131313, -1, -1` (1.11:1); `SHADOW_FG, 0x737373, -1, -1`; `RAW_FG, 0xd4d4d4, -1, 3`
  - light_plus: `RAISE, 0xebebeb, -1, -1` (17.62:1); `RAISE_FLOAT, 0xe0e0e0, -1, -1` (15.91:1); `SHADOW, 0xe6e6e6, -1, -1` (1.25:1); `SHADOW_FG, 0x858585, -1, -1`; `RAW_FG, 0x000000, -1, 1`
  - PILL in those six palettes: the palette's own SELECTION value, 256 as SELECTION's, 16 index that palette's BLUE 16 index (the comfort council's rule).
  - BAND in those six palettes: the councils gave no value, so the planner's rule, which the delivery records in its spec: BG mixed 5% toward FG in OKLab, 256 the nearest index, no 16 index.

  Contrast to pin (24-bit / 256), carat-dark after every fix: text on the editor (FG on BG) 11.77 / 11.84; text on the cursor line 10.83; text on a float 10.42; text on SELECTION 8.63 / 6.77; code span (RAW_FG on RAISE) 9.75 / 9.17; status bar text (PANEL_FG on PANEL) 9.98 / 7.90; NORMAL pill (PANEL_FG on PILL) 8.62 / 6.76; comment on the editor 5.27 / 5.62; comment in a float 4.67 / 4.99; keyword on the editor 5.32 / 5.39, on the cursor line 4.90, in a float 4.71 / 4.78, in the sidebar 5.67 / 5.92; line numbers (FAINT on BG) 3.54 / 3.75, in a float 3.13 / 3.33; error (RED on BG) 5.29 / 5.87, in a float 4.69 / 5.22; status quiet text (PANEL_DIM on PANEL) 6.21 / 4.78; server ready (PANEL_GREEN on PANEL) 6.49 / 4.51; error count (PANEL_RED on PANEL) 4.73 / 4.91; matched letters (MARK on FLOAT) 4.81 / 5.42; current match (ON_ACCENT on INC_SEARCH) 5.43 / 6.10; text on the search tint (ON_SEARCH on SEARCH) 6.59 / 5.29; INSERT pill (ON_STRONG on GREEN) 7.66 / 6.76; VISUAL pill (ON_STRONG on PURPLE) 5.04 label; COMMAND pill (ON_STRONG on CYAN) 7.78 / 7.42; file icons (DIM on PANEL_NC) 6.91 / 6.99; folder icons (FAINT on PANEL_NC) 3.77 / 4.12; on BAND keyword 4.71, comment 4.66, red 4.68, FG 10.42 (all at least 4.5); float frame (BORDER on FLOAT, quiet floor 1.3) 1.72 / 1.82; SELECTION against BG 1.36 / 1.75; FLOAT against BG 1.13 / 1.13; the depth step (SHADOW on BG) 1.11 / 1.18; the pill fill against the bar 1.15.
  carat-light: FG on BG 13.13 / 15.13; on the cursor line 12.14 / 13.04; comment on BG 5.14 / 6.10, in a float 5.54 / 6.10; keyword on paper 8.98 (8.30 cursor line, 9.68 float, 8.15 sidebar, 5.96 on SELECTION); line numbers 3.53 / 3.95, in a float 3.81 / 3.95; error 7.94 / 7.03, in a float 8.56 / 7.03; status bar text 11.08 / 10.83; status quiet text 5.53 / 5.09; server ready 5.82 / 5.70; error count 7.14 / 5.03; matched letters 5.38 / 4.71; current match 4.99 / 4.71; text on the search tint 10.92 / 14.35; text on SELECTION 8.72 / 11.24; code span 11.29 / 11.90; NORMAL pill (PANEL_FG on PILL) 8.71 / 11.23; INSERT pill 6.49 / 7.96; VISUAL pill 8.97 label; COMMAND pill 5.32 / 6.45; file icons (DIM on PANEL_NC) 5.01 / 5.26; folder icons 3.21 / 3.40; BAND: FUNCTION 4.74, PURPLE 4.51 at 256, FAINT label 3.32; float frame 1.65 / 1.90; SELECTION against BG 1.51 (the test's 1.5 floor holds at 24 bits) / 1.35; FLOAT against BG 1.08 / 1.00; the depth step 1.24 / 1.40.
  Accepted residuals, not tested: Terminal.app light draws BG and FLOAT both as 231, so the frame (1.90:1) carries a float's edge and the completion menu is framed (look two); dark FLOAT equals CURSOR_LINE at 256 (235), floats never cover the cursor row; dark KEYWORD 138 on SELECTION 238 is 3.08:1 at 256; at 16 colours on GNOME black on index 3 is 4.40:1 (bold text); RAISE equals RAISE_FLOAT at 256 in dark (236), and light BAND, CURSOR_LINE, and PANEL_NC share 255, none sharing a surface.
  distinct_256_tints, the Glass warm council's old item, whole: "keep. With the merged indexes (FLOAT nearest 235, COMMENT 246, KEYWORD 138, GREEN 107, ORANGE 216, light PURPLE 96, DIFF_CHANGE 189, CYAN 25, SEARCH 228)." light_float_fill, its values part: "keep. White glass on warm paper; the light frame rises to 1.65:1 (1.90 at 256) and the completion menu gets a frame, since FLOAT equals BG at 256." (the frame is look two's L33). shadow_rule, its roles part: SHADOW and SHADOW_FG exist here; the drawing is look two's.

## Task 4: The shared groups take the Glass warm rows

- Source: the user's decisions of 2026-12-05; the Glass warm council's GROUPS and painter changes, with the refinement council's quiet pill (comfort fix 5) and code band (R4) (no backlog entry or queue line holds it)
- Heading: `glass-warm-groups`
- Where: carat/domain/themes.rb:112 (GROUPS), :130 (END_OF_BUFFER), :153 (STATUS_MODE_NORMAL, ON_STRONG on BLUE), :167 (FLOAT_TITLE, BLUE), :168 (POPUP_MENU_MATCH, BLUE bold), :183 and :184 (START_GEM_LEFT and _RIGHT), :234 (MARKUP_RAW, STRING); carat/domain/highlight.rb:62 (STATUS_MODE_NORMAL), :92 (START_GEM_LEFT), :98 (SYNTAX_FIRST = 75); carat/adapters/status_bar.rb:243 (paint_entry), :317 (paint_file_name); carat/adapters/frame_presenter.rb (the end-of-buffer rows, the start screen's sparkle); carat/domain/start_art.rb:12 (the sparkle in colour 4); test/domain_theme.rb:340 (the [75, 30, 13, 6] pin), test/adapters_status_bar.rb, test/editor_start_screen.rb
- Accepted when: rows that fail before the fix, written first, at 24-bit, 256, 16 colours, and NO_COLOR: `FLOAT_TITLE, FG, FLOAT, BOLD, BOLD` (titles in text weight, not the "this one" hue); `POPUP_MENU_MATCH, MARK, FLOAT, 0, BOLD` (matched letters in clay, regular, bold only at 16 colours; PmenuMatchSel stays FG); `MARKUP_RAW, RAW_FG, RAISE, 0, 0`, the float layer taking RAISE_FLOAT for it (a three-line special case in from_palette), RAW_FG keeping STRING's basic index at 16 colours and NO_COLOR keeping today's look; END_OF_BUFFER draws nothing on the rows past the end (no `~`); a new UI group START_SPARKLE, `MARK, NONE, 0, 0`, draws the start screen's sparkle; START_GEM_LEFT and _RIGHT keep FUNCTION and KEYWORD halves; a new UI group SHADOW, `SHADOW_FG, SHADOW, 0, 0`, for look two's depth step; `STATUS_MODE_NORMAL, PANEL_FG, PILL, BOLD, BOLD`, O-PENDING sharing it, at 16 colours black on index 4, while INSERT, VISUAL, REPLACE, and COMMAND keep their filled pills, so a fill means "not normal mode", test/adapters_status_bar.rb:249 still holding (the pill's fill differs from the bar's); the status bar's branch, progress label, and plugin segments in STATUS_DIM, bold only on the file name and the position; the reading view's code band takes BAND for its ground (in place of RAISE) with MARKUP_BAND_LABEL `FAINT, BAND`, no cursor-line tint on a band row (the block cursor alone marks it), no band at 16 colours and NO_COLOR (the 2-cell indent stays); the new UI ids sit below SYNTAX_FIRST and the UI ids renumber, the pin at test/domain_theme.rb:340 becoming [77, 30, 13, 6] (plugins name groups by string, so nothing outside carat breaks); no MARKUP_HEADING_2 or _3 and no BLUE heading is added; `make test-one T=test/domain_theme.rb`, `make test-one T=test/adapters_status_bar.rb`, and `make test-one T=test/editor_start_screen.rb` pass
- Entry: the Glass warm council's GROUPS rows, whole, as placed: "FLOAT_TITLE: Highlight::FLOAT_TITLE, FG, FLOAT, BOLD, BOLD (was BLUE). titles in text weight, not the 'this one' hue." "POPUP_MENU_MATCH: Highlight::POPUP_MENU_MATCH, MARK, FLOAT, 0, BOLD (was BLUE, BOLD). matched letters in clay, regular weight (bold only at 16 colours); PmenuMatchSel stays FG." "MARKUP_RAW: Highlight::MARKUP_RAW, RAW_FG, RAISE, 0, 0 (was STRING, no background). code span as FG on RAISE; inside floats the float layer takes RAISE_FLOAT (three-line special case in from_palette); RAW_FG keeps STRING's basic index at 16 colours, and NO_COLOR keeps today's look." "END_OF_BUFFER: draw nothing on rows past the end (no ~) (was FAINT ~). less information." "START_SPARKLE (new group): Highlight::START_SPARKLE, MARK, NONE, 0, 0 (a UI id below SYNTAX_FIRST) (was the sparkle in BLUE). ✧ in clay; the start screen is the one place the accent may be generous." "START_GEM_LEFT / RIGHT: unchanged: FUNCTION and KEYWORD halves. MARK would sit next to KEYWORD at 256 (173 / 174 territory)." "SHADOW (new group): Highlight::SHADOW, SHADOW_FG, SHADOW, 0, 0 (UI id below SYNTAX_FIRST) (was none). the depth step under modal floats only." "status bar: branch, progress label and plugin segments in STATUS_DIM; bold only on the file name and the position (was PANEL_FG, several bold runs). fewer bold runs, a calmer bar." The comfort council's quiet pill: "GROUPS `Highlight::STATUS_MODE_NORMAL, PANEL_FG, PILL, BOLD, BOLD` (O-PENDING shares it); 8.62 / 6.76:1 dark, 8.71 / 11.23 light; the fill 1.15:1 against the bar, 13 times less light than the teal pill; INSERT, VISUAL, REPLACE and COMMAND keep filled pills, so a fill means 'not normal mode'. At 16 colours the row keeps black on index 4." The user: "A quiet NORMAL pill (fill #3d322b dark, #dec5b1 light) instead of teal" ("approve the first 3 please"). The code band (R4): "On BAND: no cursor-line tint inside a band (the block cursor alone marks the row); MARKUP_BAND_LABEL is FAINT on BAND (3.13 / 3.33 dark, 3.32 light). At 16 colours and NO_COLOR there is no band; task 10's 2-cell indent stays." (task 10 is reading-look's code band; this task triages against main when it starts, and if reading-look's band is not on main yet, the BAND group is defined here and the band takes it when it lands). The heading split the Glass warm council proposed ("MARKUP_HEADING BLUE bold (h1); new MARKUP_HEADING_2 FG bold; new MARKUP_HEADING_3 DIM bold") is replaced by the user's bold FG headings in reading-nav's task 8 and is not done here.

## Task 5: The icon set: seven unicode changes, quiet colours, and the changed sign's own shape

- Source: the user's decisions of 2026-12-05; the Glass warm council's icon refresh and old items start_sparkle_is_ai_mark (its glyph), glyph_double_meanings, and explorer_type_mark_drift; the refinement council's ICON_RUBY DIM (comfort fix 3) and colour-blindness F6 (no backlog entry or queue line holds it)
- Heading: `icon-refresh`
- Where: carat/domain/icons.rb:60 (UNICODE), :64 (symlink `→`), :72 (json `▣`), :75 (makefile `▤`), :76 (shell `▶`), :77 (c `□`), :78 (yaml `▥`), :97 (git_changed `▎`), :41 to :43 (the nerd kind_method, kind_function, and kind_constructor sharing U+EA8C); carat/domain/themes.rb:218 to :230 (ICON_* rows: folder BLUE, ruby RED, the rest per type); carat/domain/start_art.rb:12 (the sparkle); test/domain_icons.rb; the openspec spec scenario that every non-kind unicode glyph is non-ASCII; docs/design.md section 4 (the glyph table and the audit notes)
- Accepted when: test/domain_icons.rb rows written first, failing before: the unicode set draws `↦` for symlink (freeing `→`), `$` for shell (no emoji form), `╏` U+254F for git_changed (apart from added `▎` by shape, from the guide `┊` by weight), `✧` U+2727 for the start sparkle (`✦` stays the AI's), `≡` for json, toml, and yaml (data is one meaning), and `•` for makefile and c (dropping `▤` and `□`); kept: `▸ ▾ • ● ▎ ✖ ▲ ◆ ◇ ◊ ¶ ± ⊘ ↑ ↓ ▁ ▔` and the completion kind letters (no `ƒ § π`); never used: `▹ ▿ ◦ ◌ ⇡ ⇣ ✕ ℂ ⊡ ⊞ ≣`; the one-meaning table drops `▣`, `•` gains holders that share one meaning, `▎` keeps current and git_added; the rule "every non-kind unicode glyph is non-ASCII" is amended for `$` with its openspec scenario changed (`▷` U+25B7 is the fallback if the delivery wants no spec change); the ascii set is unchanged (its `+ ~ _` signs already differ); the nerd set's kind_method, kind_function, and kind_constructor each draw their own glyph from the nf-cod range U+EA60 to U+EBEB the set already uses (not nf-md, which is v3 only), each one cell; GROUPS rows: ICON_FOLDER FAINT, ICON_RUBY DIM (the `◊` carries the type), and ICON_DEFAULT, ICON_SYMLINK, ICON_JSON, ICON_MARKDOWN, ICON_TOML, ICON_MAKEFILE, ICON_SHELL, ICON_C, ICON_YAML, ICON_GIT, ICON_LOCK all DIM; git letters keep their colours; docs/design.md section 4 describes the glyph set the explorer draws (no coloured type dot; `▸ ▾` keep one meaning, collapsed or expanded; `→` only a whitespace mark; `╏` the changed sign); `make test-one T=test/domain_icons.rb` and `make test-one T=test/domain_theme.rb` pass
- Entry: the Glass warm council's icons, whole: "unicode: Refreshed, seven changes: ↦ symlink (frees → for the tab mark), $ shell (no emoji form), ╏ U+254F git changed (apart from added ▎ by shape, from the guide ┊ by weight), ✧ U+2727 start sparkle (✦ stays the AI's), ≡ for json, toml and yaml (data is one meaning), • for makefile and c (drops ▤, □). Kept: ▸ ▾ • ● ▎ ✖ ▲ ◆ ◇ ◊ ¶ ± ⊘ ↑ ↓ ▁ ▔ and the completion kind letters (no ƒ § π). Rejected: ▹ ▿ ◦ ◌ ⇡ ⇣ ✕ ℂ ⊡ ⊞ ≣." "colours: ruby IDENTIFIER (dusty rose #e3a0a0 dark, #a3464e light), every other file icon DIM, folders FAINT; letters for git states keep their colours." (overridden by the refinement council's comfort fix 3, which the user took: "ICON_RUBY to DIM like every other file icon (the ◊ glyph carries the type)"). "nerd: Kept and recoloured through the same DevIcon rows (one-cell glyphs only). kind_method, kind_function and kind_constructor stop sharing U+EA8C: each gets its own glyph from the nf-cod range E A60 to EBEB the set already uses (picked against the Nerd Fonts cheat sheet in round 2; not nf-md, which is v3 only)." "ascii: Unchanged." "tests: test/domain_icons.rb first: the case rows for the changed glyphs, the one-meaning table (▣ goes, • gains holders sharing one meaning, ▎ keeps current and git_added), and the rule that every non-kind unicode glyph is non-ASCII is amended for $ (its openspec scenario changes; ▷ U+25B7 is the fallback if no spec change is wanted)." The old items: "start_sparkle_is_ai_mark: keep. ✧ U+2727 in MARK; ✦ stays the AI's." "glyph_double_meanings: keep. Partly: ↦ for symlinks frees →; git changed takes ╏; ▸ ▾ keep one meaning (collapsed or expanded) and design.md is reworded." "explorer_type_mark_drift: keep. A doc change: design.md section 4 describes the glyph set the explorer draws." Colour blindness F6: "confirm ╏ for changed. The recommendation's icon refresh makes added ▎ vs changed ╏ a shape pair in the unicode set. Ascii (`+ ~ _`) and nerd (U+F457, U+F459, U+F458) already differ. Before it, this was the one sign pair told by colour alone." The one-time Terminal.app check of these glyphs is the note in the Decisions, not this task.

## Task 6: The git diff draws added and removed lines in their own groups, the prefix held

- Source: the user's decisions of 2026-12-05; the Glass warm council's git diff tokens row; the refinement council's colour-blindness F7 (no backlog entry or queue line holds it)
- Heading: `diff-groups`
- Where: carat/plugins/git/plugin.rb:177 (`@groups = [group(host, "Comment"), group(host, "Function"), group(host, "String"), group(host, "Exception")]`); carat/plugins/git/diff_tokens.rb (the token kinds of a diff row); carat/plugins/git/file_view.rb:293 (diff_rows); test/editor_git_diff.rb, test/plugins_git_status.rb
- Accepted when: rows that fail before the fix, written first: an added line draws in the "Added" group and a removed line in "Removed" (red is delete, design.md section 3; the keyword colour stops meaning deleted, and carat-blue's deleted lines turn from purple to its red); the hunk header draws FOLDED (DIM); the four header lines (diff, index, ---, +++) are hidden; the `+` or `-` prefix stays in column 1 of every added and removed line, held by a row at 24-bit, 16 colours, and NO_COLOR (F7, the only cue on a diff row that is not colour); `make test-one T=test/editor_git_diff.rb` passes
- Entry: the Glass warm council: "git diff tokens: carat/plugins/git/plugin.rb: group(host, "Added") and group(host, "Removed") in place of "String" and "Exception"; hunk header FOLDED (DIM); the four header lines hidden (was String / Exception). red is delete (design.md section 3); the keyword colour stops meaning deleted; carat-blue's deleted lines turn from purple to its red." The refinement council, F7: "confirm the diff view's Added and Removed groups, and keep the `+` / `-` prefix in column 1 of every diff line, with a test. It is the only non-colour cue on a diff row." The heading's drawn `^A` and the title `Diff <path>` are N8 in docs/sprints/deferred.md.

## Task 7: The language server state reads by name and glyph, not by a coloured dot

- Source: the user's decisions of 2026-12-05; the Glass warm council's old item lsp_starting_state; the refinement council's colour-blindness F5 (no backlog entry or queue line holds it)
- Heading: `server-state`
- Where: carat/adapters/status_bar.rb:153 (lsp_group), :337 (paint_lsp), :356 (lsp_width); carat/domain/icons.rb (`error` `✖`, ascii `x`); test/adapters_status_bar.rb
- Accepted when: test/adapters_status_bar.rb rows written first, one per state, failing before: ready draws the server name alone in STATUS_DIM; starting draws the name and a dim `…` (`...` in ascii); error draws `✖ ruby-lsp`, the glyph and the name in bold PANEL_RED (`x` under ascii); no coloured dot is drawn in any state; the segment's width follows (2 more cells only while in error); at 16 colours and NO_COLOR the three states still differ by glyph and text; `make test-one T=test/adapters_status_bar.rb` passes
- Entry: the Glass warm council: "language server state: ready: the server name alone; starting: the name and a dim …; error: the name in bold PANEL_RED (was a green or yellow dot). no state carried by colour alone." and "lsp_starting_state: keep. Ready is the name alone, starting the name and a dim …, error the name in bold red; the coloured dot goes." The refinement council, F5: "`✖ ruby-lsp` in bold PANEL_RED for a language server in error (`x` in ascii). Test first: the status bar segment rows for the three states." Its reason: without the dot, error against ready is told only by red and bold, 5.3 deutan dark and 3.3 light; the glyph makes it a shape pair, and `✖` already means error.

## Task 8: No cursor line and no indent guides inside a visual selection

- Source: the user's decisions of 2026-12-05; the Glass warm council's code-and-process line; the refinement council's colour-blindness F10 (no backlog entry or queue line holds it)
- Heading: `visual-calm`
- Where: carat/adapters/line_painter.rb (the cursor-line layer under a row), carat/adapters/indent_guides.rb (the guides drawn per row); carat/domain/mode.rb (VISUAL, VISUAL_LINE, VISUAL_BLOCK); test/adapters_screen_presenter.rb, test/adapters_frame_presenter.rb
- Accepted when: rows that fail before the fix, written first: while a visual selection exists (charwise, linewise, or blockwise) no row takes the cursor-line tint and the cursor's number is not bold-brightened by the cursor line; no indent guide is drawn on a selected cell; leaving visual mode brings both back on the next frame; at 16 colours the cursor-line underline is also absent during a selection; `make test-one T=test/adapters_frame_presenter.rb` passes
- Entry: the Glass warm council: "No cursor line while a visual selection exists, and no indent guides inside it." Its noise fix: "Visual selection: no indent guides inside it." The refinement council, F10: "confirm no cursor line during a visual selection (in the recommendation). Selection vs cursor line is 6.6 with normal vision, 5.4 P: a lightness step that fails for everyone and has no other cue."

## Task 9: Indent guides for the cursor's block only, by default (low priority)

- Source: the user's decisions of 2026-12-05 (the refinement council's comfort fix 6, low priority; the Glass warm council offered the same default for round 2) (no backlog entry or queue line holds it)
- Heading: `guides-scope`
- Where: carat/domain/options.rb:45 (indentguides, a bool today) and its parse table; carat/adapters/indent_guides.rb; config/default.caratrc:66 (`option.indentguides true`); the openspec scenario of option.indentguides; test/domain_options_config.rb, test/adapters_frame_presenter.rb
- Accepted when: rows that fail before the fix, table-driven per value: `option.indentguides` takes `scope` besides `true` (all guides) and `false` (none); `scope` draws only the guide of the cursor's block (GUIDE_SCOPE), and is the default in config/default.caratrc; `true` keeps today's drawing; guide_order and the GUIDE contrast rules unchanged; a docs row; `make test-one T=test/domain_options_config.rb` passes
- Entry: the comfort council: "Indent guides for the cursor's block only, by default: `option.indentguides` takes `scope` (the default in config/default.caratrc) besides `true` (all) and `false`. Cost: the option's parse table and its openspec scenario; guide_order and the GUIDE contrast rules unchanged." Its reason: "Indent guides ┊, GUIDE #3b352f, 1.40:1: 83 glyphs: 11.4% of the ink, 1.2% of the light. Draw only the cursor's block (GUIDE_SCOPE) by default. The other guides are texture: a dotted column repeated down every nested block of long code, read past 99% of the time." The Glass warm council: "Indent guides for the cursor's scope only, by default (today guides are 11 percent of the editor's cells): offered to the user in round 2 as a default, not decided here." The refinement council's placement: "option.indentguides scope (low priority)".

## Task 10: docs/design.md becomes Glass warm, and opens with who carat is for

- Source: the user's decisions of 2026-12-05: "The style is renamed from Facet to Glass warm in docs/design.md (title and every reference)" and "Who carat is for first (record in docs/design.md's opening)"; the Glass warm council's old items deleted_file_missing_in_tree and replace_mode_missing (no backlog entry or queue line holds it)
- Heading: `design-glass-warm`
- Where: docs/design.md:1 (`# carat's look: Facet`), :3 and :5 (Facet in the opening), :17 (Motion, left to the motion sprint), :18 (the pills), section 3 (:31 to :54, the roles table, the contrast targets, the open questions), section 5 (:94, One accent: sapphire), section 7 (:111, Known drift), section 8 (:118, the elements); docs/codebase-map.md if it names Facet; a tools test (tools/glass_warm_docs_test.sh, wired into tools/tools_test.sh and docs/codebase-map.md) that reads docs/design.md
- Accepted when: a tools test written first, failing before: docs/design.md's title is `# carat's look: Glass warm` and no line of it says Facet; its opening says who carat is for first, in substance: "carat is for a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs, and long code; every look decision is judged by that day."; section 3 gives the carat-dark and carat-light values of task 3 (the roles table rewritten: the warm values, BAND, PILL, RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, and the contrast targets measured: code text 11.77:1 dark and 13.13:1 light), names carat-blue as today's blue palettes kept as a theme, and moves the two open questions (light BORDER `#c9cdd9`, light SEARCH `#f7e3a1`) to carat-blue's light variant, where the queue's Pool item 13 (`light-theme-contrast`) still holds them; the accent is clay (MARK `#d97757` dark, `#a94f2c` light) for "this one", the start screen being the one place it may be generous, and the pill rule reads "NORMAL is the quiet pill; a filled pill means another mode" in sections 1, 3, and 5; section 8 says the tree shows what is on disk and the git panel lists deletions; section 7 gains the known-drift row for the missing REPLACE mode pill (replace_mode_missing, no code this round); `sh tools/glass_warm_docs_test.sh` passes
- Entry: the user's decisions: "The style is renamed from Facet to Glass warm in docs/design.md (title and every reference)." "Who carat is for first (record in docs/design.md's opening): a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs and long code; every look decision is judged by that day. The user: "I'm a developer that focus everything in backend and now I'm a lot of time using Claude code terminal and reading a lot of documentation. So I stay a long time seeing the terminal."" The Glass warm council: "The style is renamed from Facet to Glass warm in docs/design.md (title and every reference) through round 2's proposal." "deleted_file_missing_in_tree: drop. The tree shows what is on disk; the git panel lists deletions. design.md says so." "replace_mode_missing: keep. Only as a known-drift row in design.md section 7; no code this round." The comfort council: "design.md sections 1, 3 and 5 reworded ("NORMAL is the quiet pill; a filled pill means another mode")." The refinement council's rule for the other rewrites: "design.md rewrites ride with the sprint that lands each rule: Motion (motion sprint), the table rhythm and the heading bold (reading-nav), the pill rule (palette sprint, if chosen), the grid (first look sprint)."

## Task 11: Hover and completion docs draw frameless tables at the float's measure (R8, low priority)

- Source: the user's decisions of 2026-12-05; the refinement council's R8, placed in Glass warm round 2's palette sprint at low priority (no backlog entry or queue line holds it)
- Heading: `float-tables`
- Where: carat/use_cases/docs/show_hover.rb:28 (WIDTH = 80); carat/use_cases/completion/show_completion_docs.rb:33 (WIDTH = 60); carat/domain/markdown_text.rb (the float surface of reading-look's task 1, and reading-nav task 7's fit: column_widths, cell_lines, draw_plain, draw_records); test/domain_markdown_text.rb, test/adapters_hover.rb
- Accepted when: rows that fail before the fix, written first: in a hover or completion-docs float, prose wraps at min(72, inner width); a table draws frameless with the fit of reading-nav task 7 at the float's measure, all on FLOAT (header DIM 5.75:1, the rule `─` FAINT 3.13:1, `-` in ascii), records when the fit fails, no row ruler and no blank rows (floats keep "no padding rows"); code spans on RAISE_FLOAT; code blocks keep their 2-cell indent with no band; today's FG frame inside a BORDER frame and the ascii `+-|` nested in a `+-|` float are gone; this task starts once reading-nav (docs/sprints/sprint.20261204T152749Z.md) merged, and the delivery defers it otherwise; `make test-one T=test/adapters_hover.rb` passes
- Entry: the refinement council's R8: "Hover and completion docs (show_hover.rb WIDTH 80, show_completion_docs.rb WIDTH 60). Wrong: Hover prose wraps at the float's inner width (up to 76), past the reading measure. A bordered table inside a framed float draws a box inside a box: two frames in BORDER and FG around 3 rows. Fix, low priority (Glass warm round 2): Float prose at min(72, inner width). Float tables use the same frameless drawing, all on FLOAT: header DIM (5.75:1), rule FAINT (3.13:1), the same fit and records at the float's measure. Floats get no ruler and no blank rows in tables, since floats keep "no padding rows". Code spans RAISE_FLOAT. Code blocks keep their 2-cell indent with no band." Its section 4: "Popups (hover, completion docs): frameless too, with the same fit at the float's measure, all on FLOAT (header DIM 5.75:1, rule FAINT 3.13:1), code spans on RAISE_FLOAT, no ruler and no blank rows (floats keep "no padding rows"). Prose wraps at min(72, inner width). This ends today's FG frame at 11.47:1 inside a BORDER frame and the ascii `+-|` nested in a `+-|` float. Low priority."
