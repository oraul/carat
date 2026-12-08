feat(finder): split the preview in thirds with an honest cut

## Summary

The finder and grep preview now gives the list a third of the frame, ends a cut preview line in a dim ellipsis, hides the indent a grep preview's rows share, and cuts finder paths from the left so the file name stays visible. It also hands back the cells that floats reserved for the depth step where no step is drawn (16 colours, NO_COLOR). The user's decision of 2026-12-07 on the preview council took candidate B, thirds and an honest cut, because the list kept half the frame however short its paths were while the preview cut code with no sign of it. The left cut and the narrower list ship together so a narrow list never shows a right cut.

---

## Changes

- Change the finder and grep list to a third of the frame, with grep's path column giving way before its code column gets fewer than 16 cells
- Cut finder paths from the left with a dim ellipsis, at a slash when the tail fits, counting terminal cells so wide characters are cut right
- End a preview line that runs past the last text cell in a dim ellipsis, with trailing spaces trimmed, while a window keeps the clean cut
- Hide the indent a grep preview's shown rows share, keeping its bar column and space
- Add FloatFrame step so the host answers the depth step's cells, and take those cells back in the finder, grep, and command palette pickers where no step is drawn
- Raise the plugin API to 2.24 for the new host call and move the manifest, side width, and plugin-version tests that pinned 2.23
- Update the file-finder, command-palette, and plugin-host specs, docs/design.md, docs/plugins.md, and docs/codebase-map.md to match

---

## Testing

- Run sh tools/workflow.sh tdd for the change, every done task proves red before its fix and green after, exit 0
- Run make test-one for the finder thirds test and the wide character left cut test, both pass
- Run the security review of the diff from origin/main, no security finding
- Run the code review of the diff from origin/main, round 1 found five findings on the API bump leaving checks at 2.23 and on the left cut counting characters, all fixed test first, and the next round had none open
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, passes

---

## Notes

The two spec-names test commits only name archived scenarios in their tests so the scenarios gate finds them. Candidate D's stacked preview under 100 columns, candidate A, candidate C, and D's half split for grep stay out of scope. No layer, port, key, option, command, or file format changes, so docs/architecture.md and docs/compatibility.md stay as they are.
