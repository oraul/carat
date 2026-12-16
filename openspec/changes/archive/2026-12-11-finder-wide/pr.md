feat(finder): span the screen, wrap previews, page with ctrl-d u

## Summary

The finder and grep float now spans the screen, its preview wraps long lines with a faint wrap mark instead of cutting them, and Ctrl-D and Ctrl-U page the finder's lists by half a page. On a laptop terminal at 120 to 200 columns the old float left columns empty, cut most paths from the left, and ended many preview rows in an ellipsis, which the user found small and unreadable, and they asked for paging keys. The float painter gains an opt-in wrap option so every other float keeps its paint, and the plugin API minor goes from 2.25 to 2.26.

---

## Changes

- Change the finder and grep float to span the screen (width is the columns minus 2, left edge at column 1, the same rows as before), with the list as wide as the widest path of its listing, read once when the picker opens so typing never moves the joint and the preview keeps at least 80 text cells where the screen has them.
- Add a wrap option to the host float painter and to the plugin API's float options (false by default, API minor 2.26): a line longer than the text room wraps on further rows that start with a faint wrap mark in the mark column, after a hang of at most 24 cells and half the room, breaking after the last space or one of a few punctuation marks near the row's end.
- Change the finder and grep previews to open with wrap, so no preview row ends in an ellipsis, and make the grep preview's centring count wrapped rows.
- Add Ctrl-D and Ctrl-U to the finder's files, grep, buffer, and recent lists, moving the highlight half a page with the list keeping its own top and the preview following with one read per key.
- Bind the paging keys in the finder's prompt only, so the command line and the palette keep Ctrl-U as delete line, and add the hint for them to the preview's bottom border.
- Fix a wrapping float so that it refuses a selected menu row with an error instead of silently drawing no highlight, a review finding.
- Document the new placement, list width, wrap rule, paging keys, and API minor in the design, plugins, actions, compatibility, and codebase-map docs, and restate the file-finder and plugin-host specs through the archived change.
- Restate the rows of the existing finder and float tests whose boxes moved with the removal of the 140-column cap, and add new tests for the wide box, the preview wrap, the paging keys, their border hint, and the wrap menu refusal.

---

## Testing

- Run the tests of every task in a throwaway worktree through the workflow's tdd step, which confirmed tasks 1.1, 2.1, 2.2, 3.1, 3.2, and 4.1: each red commit fails and each fix commit passes.
- Run make test-one for the wide box, preview wrap, paging, paging keys, wrap menu, and float painter tests, all pass.
- Run the security review of the branch diff, which reported no finding.
- Run the code review of the branch diff, whose one finding, that a wrapping float ignored the menu row, was applied test first as task 4.1 and the final round reported no finding.

---

## Notes

The containers-log-view and containers-log-grep sprints run in parallel and may merge first; where this change builds on their text (the section 8 keys line of the design doc, the logs float named in the centring text), it is written to read correctly on its own and needs only a merge when theirs lands, and the API minor is one above main's at delivery. The stacked preview under 100 columns and a name-first finder list stay set aside, and the finder backlog sweep runs after this change.
