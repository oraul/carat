feat(theme): add the Glass warm palette and carat-blue

## Summary

Gives carat the Glass warm palette: carat-dark and carat-light become a warm dark and a warm light palette picked by the background the terminal reports, and today's blue palettes stay as carat-blue. The default look is now judged for a backend developer who reads documentation, logs, diffs, and long code in a terminal all day, and this is the first of five Glass warm sprints, the palette. The palette gains seven roles (57 in all), the shared groups, icons, git diff, server state, and visual selection follow the new values, and docs/design.md is renamed to Glass warm.

---

## Changes

- Change Themes.find to take the reported terminal background, so carat-dark and carat-light are one family picked by the report, and repaint once when the answer arrives after the first frame, including in the real input loop.
- Add carat-blue, today's two palettes unchanged, known in .caratrc, on set theme, and on colorscheme.
- Add the roles RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, BAND, and PILL to every palette and give carat-dark and carat-light the Glass warm values, with MARK the accent.
- Retune the shared groups: titles in text weight, matched letters in the accent, code spans on the raise, no tilde past the end, the start sparkle and the shadow as groups of their own, a quiet NORMAL pill, and the reading view's code band on BAND.
- Draw the git diff's added and removed lines in their own groups with the plus or minus prefix held in column 1, and keep a modal float dimming them.
- Show the language server state by name and glyph with no coloured dot, and draw no cursor line and no indent guide inside a visual selection.
- Change seven unicode icons, give the nerd method, function, and constructor kinds their own glyphs, and draw file icons in DIM and folders in FAINT.
- Add option.indentguides scope, the default, which draws only the cursor's block guide.
- Document the change: docs/design.md becomes Glass warm and opens with who carat is for, and docs/compatibility.md, the code comments, and the plugin version pins (API 2.22) match.
- Give the benchmark terminal a background, let tdd confirm a command several tasks share, and add tools/glass_warm_docs_test.sh with its refusal rows.

---

## Testing

- Confirm every done task with tools/workflow.sh tdd, each red commit failing and each fix passing in a throwaway worktree, exit 0.
- Run make check-stage S=test-run, 274 of 274 test files pass.
- Run make check-stage S=docs-lint and make check-stage S=gates, both pass.
- Run the security review of the worktree diff over four rounds: the findings of the first three rounds became tasks 12.1 to 14.2, each closed test first, and the last round had no open finding.
- Run the code review of the worktree diff over the same four rounds: its findings (stale plugin pins, docs still naming the sapphire pill, a missing refusal row, dimmed diff lines behind a float, a late background that did not redraw) are closed the same way, and the last round had no open finding.

---

## Notes

Sprint task 11, hover and completion docs tables drawn frameless at the float's measure, is deferred with its whole entry to docs/sprints/deferred.md because it waits on reading-nav's fit, which has not merged. The diff's plus or minus staying visible when a long line scrolls sideways is also recorded there as an idea. Task 6.2 is a dup-of 6.1: the prefix already sat in column 1 on main, so its guard test has no red commit. The look, gutter, float, panel, and motion sprints follow as their own deliveries.
